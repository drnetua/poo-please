extends Node
## Plays a sequence of BeatDef on the visor. Text is resolved via tr(beat.id) so
## translations never touch code (glossary rules 13-14). Advances with the "advance"
## action, or by itself every `auto_seconds` when that is > 0 (lines during play).
## Expects to be a child of the Visor (which has show_message()).

signal finished
signal line(id: StringName)   ## Each line as it shows (the in-room ending follows them).

@onready var _visor: Node = get_parent()
var _queue: Array = []
var _active := false
var _auto := 0.0
var _serial := 0   ## Invalidates timers from an earlier play().

func play(beats: Array, auto_seconds: float = 0.0) -> void:
    if _active and _auto > 0.0 and auto_seconds > 0.0:
        _queue.append_array(beats)   # lines during play queue up behind each other
        return
    _queue = beats.duplicate()
    _auto = auto_seconds
    _active = true
    _serial += 1
    _next()

func is_active() -> bool:
    return _active

func _next() -> void:
    if _queue.is_empty():
        _active = false
        _show("")
        finished.emit()
        return
    var beat: BeatDef = _queue.pop_front()
    if Game.profile != null:
        Game.profile.mark_scene(beat.id)
    _show("%s%s" % [_tag(beat.speaker), tr(beat.id)])
    line.emit(beat.id)
    if _auto > 0.0:
        var serial := _serial
        get_tree().create_timer(_auto).timeout.connect(func() -> void:
            if serial == _serial and _active:
                _next())

func _show(text: String) -> void:
    if _visor != null and _visor.has_method("show_message"):
        _visor.show_message(text)

func _unhandled_input(event: InputEvent) -> void:
    if _active and _auto <= 0.0 and event.is_action_pressed("advance"):
        get_viewport().set_input_as_handled()
        _next()

func _tag(speaker: int) -> String:
    match speaker:
        GameEnums.Speaker.PATCH:
            return "PATCH: "
        _:
            return ""   ## Management reads as system text; people never speak (rule 14).
