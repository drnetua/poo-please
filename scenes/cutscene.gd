extends Node
## Plays one draft cutscene (Game.pending_cutscene) via an AnimationPlayer, then
## goes to Game.cutscene_back. A cutscene with no animation yet shows a title card
## for a few seconds instead. An optional end line (def.end_key) follows, white on
## black. Skippable with "advance" or Esc (mvp.md).

const CARD_SECONDS := 3.0

@onready var _player: AnimationPlayer = $AnimationPlayer
var _def: CutsceneDef
var _done := false
var _ending := false

func _ready() -> void:
    _def = Game.pending_cutscene
    if _def != null and _player.has_animation(_def.animation):
        _player.animation_finished.connect(func(_a: StringName) -> void: _after())
        _player.play(_def.animation)
    elif _def != null:
        _card(tr(_def.title_key), true)
        get_tree().create_timer(CARD_SECONDS).timeout.connect(_after)
    else:
        _finish.call_deferred()   # can't change scene from inside _ready

func _unhandled_input(event: InputEvent) -> void:
    var skip := event.is_action_pressed("advance") or event.is_action_pressed("ui_cancel")
    if skip and (_def == null or _def.skippable):
        get_viewport().set_input_as_handled()
        if _ending:
            _finish()
        else:
            _after()   # skipping the film still shows the end line

## The film is over: show the end line if there is one, else leave.
func _after() -> void:
    if _done or _ending:
        return
    if _def == null or _def.end_key == &"":
        _finish()
        return
    _ending = true
    _card(tr(_def.end_key), false)
    get_tree().create_timer(CARD_SECONDS).timeout.connect(_finish)

func _card(title: String, draft: bool) -> void:
    %Title.text = title
    %Subtitle.visible = draft
    %Card.visible = true

func _finish() -> void:
    if _done:
        return
    _done = true
    if not Game.cutscene_queue.is_empty():
        var rest := Game.cutscene_queue.duplicate()
        Game.play_cutscene(rest.pop_front(), Game.cutscene_back, rest)
    else:
        Game.go_to(Game.cutscene_back)
