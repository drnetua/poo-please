class_name ToneSynth
extends RefCounted
## Placeholder sounds made in code (the author supplies real files later; a SoundCue
## with a stream skips this). A cue becomes a short enveloped tone/noise with a pitch
## sweep, or — when it has notes — a looping tune "too perfect" (style-and-music.md).
## Pure and autoload-free; 16-bit mono at RATE.

const RATE := 22050
const ATTACK := 0.01

static func make(cue: SoundCue) -> AudioStreamWAV:
    if not cue.notes.is_empty():
        return make_loop(cue.notes, cue.bpm)
    var n := maxi(1, int(cue.seconds * RATE))
    var rng := RandomNumberGenerator.new()
    rng.seed = hash(cue.id)
    var data := PackedByteArray()
    data.resize(n * 2)
    var phase := 0.0
    for i in n:
        var t := float(i) / RATE
        var k := float(i) / n
        phase += TAU * cue.hz * (1.0 + cue.sweep * k) / RATE
        var tone := sin(phase)
        var v := lerpf(tone, rng.randf_range(-1.0, 1.0), clampf(cue.noise, 0.0, 1.0))
        var env := minf(1.0, t / ATTACK) * (1.0 - k) * (1.0 - k)
        data.encode_s16(i * 2, int(clampf(v * env, -1.0, 1.0) * 26000.0))
    return _wav(data, false)

## One soft note per beat, looping forever.
static func make_loop(notes: PackedFloat32Array, bpm: float) -> AudioStreamWAV:
    var beat := maxi(1, int(60.0 / maxf(bpm, 1.0) * RATE))
    var data := PackedByteArray()
    data.resize(beat * notes.size() * 2)
    for j in notes.size():
        var phase := 0.0
        for i in beat:
            var k := float(i) / beat
            phase += TAU * notes[j] / RATE
            var v := (sin(phase) + 0.3 * sin(phase * 2.0)) * 0.6 * minf(1.0, k * 40.0) * (1.0 - k * 0.7)
            data.encode_s16((j * beat + i) * 2, int(clampf(v, -1.0, 1.0) * 20000.0))
    return _wav(data, true)

static func _wav(data: PackedByteArray, loop: bool) -> AudioStreamWAV:
    var w := AudioStreamWAV.new()
    w.format = AudioStreamWAV.FORMAT_16_BITS
    w.mix_rate = RATE
    w.stereo = false
    w.data = data
    if loop:
        w.loop_mode = AudioStreamWAV.LOOP_FORWARD
        w.loop_end = data.size() / 2
    return w
