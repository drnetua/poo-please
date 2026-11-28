extends Node
## Plays one draft cutscene (Game.pending_cutscene) via an AnimationPlayer, then
## returns control. Skippable with "advance" (mvp.md: every draft cutscene is skippable).

@onready var _player: AnimationPlayer = $AnimationPlayer
var _def: CutsceneDef

func _ready() -> void:
    _def = Game.pending_cutscene
    if _def != null and _player.has_animation(_def.animation):
        _player.animation_finished.connect(func(_a: StringName) -> void: _finish())
        _player.play(_def.animation)
    else:
        _finish()

func _unhandled_input(event: InputEvent) -> void:
    if event.is_action_pressed("advance") and (_def == null or _def.skippable):
        _finish()

func _finish() -> void:
    Game.go_menu()
