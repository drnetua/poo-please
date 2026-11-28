extends Node
## Plays a sequence of BeatDef on the visor. Text is resolved via tr(beat.id) so
## translations never touch code (glossary rules 13-14). Advance with the "advance" action.
## Expects to be a child of the Visor (which has show_message()).

signal finished

@onready var _visor: Node = get_parent()
var _queue: Array = []
var _active := false

func play(beats: Array) -> void:
    _queue = beats.duplicate()
    _active = true
    _next()

func _next() -> void:
    if _queue.is_empty():
        _active = false
        finished.emit()
        return
    var beat: BeatDef = _queue.pop_front()
    if Game.profile != null:
        Game.profile.mark_scene(beat.id)
    if _visor != null and _visor.has_method("show_message"):
        _visor.show_message("%s%s" % [_tag(beat.speaker), tr(beat.id)])

func _unhandled_input(event: InputEvent) -> void:
    if _active and event.is_action_pressed("advance"):
        _next()

func _tag(speaker: int) -> String:
    match speaker:
        GameEnums.Speaker.PATCH:
            return "PATCH: "
        _:
            return ""   ## Management reads as system text; people never speak (rule 14).
