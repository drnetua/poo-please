extends Node
## Plays one draft cutscene (Game.pending_cutscene) via an AnimationPlayer, then
## goes to Game.cutscene_back. A cutscene with no animation yet shows a title card
## for a few seconds instead. Skippable with "advance" or Esc (mvp.md).

const CARD_SECONDS := 3.0

@onready var _player: AnimationPlayer = $AnimationPlayer
var _def: CutsceneDef
var _done := false

func _ready() -> void:
    _def = Game.pending_cutscene
    if _def != null and _player.has_animation(_def.animation):
        _player.animation_finished.connect(func(_a: StringName) -> void: _finish())
        _player.play(_def.animation)
    elif _def != null:
        %Title.text = tr(_def.title_key)
        %Card.visible = true
        get_tree().create_timer(CARD_SECONDS).timeout.connect(_finish)
    else:
        _finish.call_deferred()   # can't change scene from inside _ready

func _unhandled_input(event: InputEvent) -> void:
    var skip := event.is_action_pressed("advance") or event.is_action_pressed("ui_cancel")
    if skip and (_def == null or _def.skippable):
        _finish()

func _finish() -> void:
    if _done:
        return
    _done = true
    Game.go_to(Game.cutscene_back)
