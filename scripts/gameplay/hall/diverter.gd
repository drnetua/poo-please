extends Node3D
## The diverter lever (room N): click to cycle Premium -> Standard -> Cleaning. The
## lever angle and the lane lamp show where the next container will go.
## Children: "Lever" (Node3D with an Area3D), "Lamp" (Label3D).

const ANGLES := {&"premium": -35.0, &"standard": 0.0, &"cleaning": 35.0}
const KEYS := {&"premium": "UI_LANE_PREMIUM", &"standard": "UI_LANE_STANDARD", &"cleaning": "UI_LANE_CLEANING"}

var lane: StringName = HallRules.STANDARD

func setup(_gameplay: Node) -> void:
    add_to_group("diverter")
    _show()

func on_press(_collider: Node, _point: Vector3) -> void:
    lane = HallRules.next_lane(lane)
    Sound.play(&"lever")
    _show()

func set_lane(to: StringName) -> void:
    lane = to
    _show()

func set_hover(on: bool, _collider: Node) -> void:
    Highlight.set_on($Lever, on)

func _show() -> void:
    create_tween().tween_property($Lever, "rotation_degrees:x", ANGLES[lane], 0.12)
    $Lamp.text = KEYS[lane]
