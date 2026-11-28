extends Node
## Plays named sound cues from data/audio/sound_bank.tres (autoload "Sound").
## Cues without a file get a ToneSynth placeholder, made once and cached. SFX go
## through a small player pool; music loops on its own player and can drag to a stop
## (the Grade 01 ending: "the tune drags and cuts out"). The reactor hum is one more
## looping player whose pitch follows the tuning (Grade 03).

signal played(id: StringName)   ## Every cue played (tests and the playtest log listen).

const BANK := "res://data/audio/sound_bank.tres"
const POOL := 8
## Every cue the code plays; the bank must have each (tests/unit/test_sound_bank.gd).
const CUES := [&"meow", &"plop", &"rustle", &"crack", &"whoosh", &"lever", &"rumble",
    &"hatch", &"rattle", &"chime", &"visor", &"scratch", &"purr", &"shutters", &"music_habitat",
    &"belt", &"scan", &"music_hall", &"jam", &"repair", &"tracks", &"report", &"hydraulic", &"meow_slow",
    &"hum", &"music_refinery", &"crystal", &"press", &"click_test", &"stand_hum", &"music_assembly",
    &"send_horn", &"arrival_chime", &"music_planet",
    &"gull", &"wind", &"clunk", &"slot_win", &"music_planet_broken"]

var _bank: SoundBank
var _cache := {}
var _players: Array[AudioStreamPlayer] = []
var _next := 0
var _music: AudioStreamPlayer
var _music_id: StringName = &""
var _hum: AudioStreamPlayer
var _music_tw: Tween   ## A running fade-out or speed change; a new tune cancels it.

func _ready() -> void:
    _bank = load(BANK)
    for i in POOL:
        var p := AudioStreamPlayer.new()
        add_child(p)
        _players.append(p)
    _music = AudioStreamPlayer.new()
    add_child(_music)
    _hum = AudioStreamPlayer.new()
    add_child(_hum)

func play(id: StringName) -> void:
    var cue := _cue(id)
    if cue == null:
        return
    var p := _players[_next]
    _next = (_next + 1) % POOL
    p.stream = _stream(cue)
    p.bus = cue.bus
    p.volume_db = cue.volume_db
    p.pitch_scale = 1.0
    p.play()
    played.emit(id)

func music(id: StringName) -> void:
    if id == &"":
        return
    if _music_tw != null and _music_tw.is_valid():
        _music_tw.kill()   # a fade-out still running must not stop this tune
    var cue := _cue(id)
    if cue == null:
        return
    if _music.playing and _music_id == id:   # already on: just undo any fade
        _music.volume_db = cue.volume_db
        _music.pitch_scale = 1.0
        return
    _music_id = id
    _music.stream = _stream(cue)
    _music.bus = cue.bus
    _music.volume_db = cue.volume_db
    _music.pitch_scale = 1.0
    _music.play()
    played.emit(id)

## Speed the tune up or slow it down (FINAL ACCELERATION: the rhythm doubles).
func music_speed(scale: float, seconds: float = 1.0) -> void:
    if _music.playing:
        _music_tw = create_tween()
        _music_tw.tween_property(_music, "pitch_scale", clampf(scale, 0.25, 4.0), seconds)

## The reactor hum: on/off, pitch_scale following how close the tuning is.
func hum(on: bool, pitch: float = 1.0) -> void:
    if not on:
        _hum.stop()
        return
    if not _hum.playing:
        var cue := _cue(&"hum")
        if cue == null:
            return
        _hum.stream = _stream(cue)
        _hum.bus = cue.bus
        _hum.volume_db = cue.volume_db
        _hum.play()
    _hum.pitch_scale = clampf(pitch, 0.25, 4.0)

func hum_pitch() -> float:
    return _hum.pitch_scale if _hum.playing else 0.0

func music_playing() -> StringName:
    return _music_id if _music.playing else &""

## Slow the tune down and fade it out over `seconds`, then stop.
func stop_music(seconds: float = 1.0) -> void:
    if not _music.playing:
        return
    if _music_tw != null and _music_tw.is_valid():
        _music_tw.kill()
    _music_tw = create_tween().set_parallel()
    var tw := _music_tw
    tw.tween_property(_music, "pitch_scale", 0.5, seconds)
    tw.tween_property(_music, "volume_db", -40.0, seconds)
    tw.chain().tween_callback(func() -> void:
        _music.stop()
        _music_id = &"")

func _cue(id: StringName) -> SoundCue:
    var cue := _bank.get_cue(id) if _bank != null else null
    if cue == null:
        push_warning("Sound: no cue '%s'" % id)
    return cue

func _stream(cue: SoundCue) -> AudioStream:
    if cue.stream != null:
        return cue.stream
    if not _cache.has(cue.id):
        _cache[cue.id] = ToneSynth.make(cue)
    return _cache[cue.id]
