extends Node3D
## A crayon drawing on the wall (level-1-room.md: a sun, clouds, a cat) that answers
## when clicked: it wobbles, scratches, and prints a short crayon message beside it
## for a few seconds. Children: meshes, an Area3D to click, and "Message" (Label3D).

const SHOW_SECONDS := 3.0
const WOBBLE_DEG := 10.0

@export var message_key: String = ""

var _serial := 0

func _ready() -> void:
    $Message.visible = false

func on_press(_collider: Node, _point: Vector3) -> void:
    answer()

func answer() -> void:
    Sound.play(&"scratch")
    var tw := create_tween()
    tw.tween_property(self, "rotation_degrees:z", WOBBLE_DEG, 0.08)
    tw.tween_property(self, "rotation_degrees:z", -WOBBLE_DEG, 0.12)
    tw.tween_property(self, "rotation_degrees:z", 0.0, 0.1)
    $Message.text = message_key   # Label3D translates it
    $Message.visible = true
    _serial += 1
    var mine := _serial
    get_tree().create_timer(SHOW_SECONDS).timeout.connect(func() -> void:
        if mine == _serial:
            $Message.visible = false)

func set_hover(on: bool, _collider: Node) -> void:
    Highlight.set_on(self, on)
