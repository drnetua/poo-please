extends Node3D
## A dial or wheel turned by dragging (the Refinery's resonance dial and feed wheel,
## the Assembly Works' balancer).
## Press on it and drag left/right: `value` runs 0..1 over DRAG_PIXELS. The child
## "Knob" turns through ANGLE across the sweep. Joins `group` so machines find it.

@export var group: StringName = &""
@export var value: float = 0.5

const DRAG_PIXELS := 500.0
const ANGLE := 270.0

var dragging := false

func setup(_gameplay: Node) -> void:
    if group != &"":
        add_to_group(group)
    _show()

func on_press(_collider: Node, _point: Vector3) -> void:
    dragging = true
    Sound.play(&"rattle")

func set_value(v: float) -> void:
    value = clampf(v, 0.0, 1.0)
    _show()

func _input(event: InputEvent) -> void:
    if not dragging:
        return
    if event is InputEventMouseMotion:
        set_value(value + event.relative.x / DRAG_PIXELS)
    elif event.is_action_released("interact"):
        dragging = false

func set_hover(on: bool, _collider: Node) -> void:
    Highlight.set_on($Knob, on)

func _show() -> void:
    $Knob.rotation_degrees.y = -(value - 0.5) * ANGLE
