extends Node3D
## The stopper (room N): click it to release the container at the front down the
## diverter's lane. Premium/Standard land in their crate at E (refused with a wobble
## if that crate is full or sealed); Cleaning goes to the cleaner.
## Children: "Button" (mesh with an Area3D).

const TRAVEL := 0.6
const ENDS := {&"premium": Vector3(0.45, 0.0, -0.55), &"standard": Vector3(0.7, 0.0, -0.55),
    &"cleaning": Vector3(0.95, 0.0, -0.3)}

var _g: Node

func setup(gameplay: Node) -> void:
    _g = gameplay

func on_press(_collider: Node, _point: Vector3) -> void:
    release()

func set_hover(on: bool, _collider: Node) -> void:
    Highlight.set_on($Button, on)

## Send the front container; false when there is none or its crate can't take it.
func release() -> bool:
    var belt := get_tree().get_first_node_in_group("belt")
    var lane: StringName = get_tree().get_first_node_in_group("diverter").lane
    var station := get_tree().get_first_node_in_group("dispatch_station")
    if belt.front() == null or (lane != HallRules.CLEANING and not station.can_take(lane)):
        _wobble()
        return false
    var unit: Node3D = belt.take_front()
    Sound.play(&"belt")
    var end: Vector3 = unit.global_position + ENDS[lane] - Vector3(belt.STOP_X, 0, 0)
    var tw := create_tween()
    tw.tween_property(unit, "global_position", end, TRAVEL)
    tw.tween_callback(func() -> void:
        if lane == HallRules.CLEANING:
            get_tree().get_first_node_in_group("cleaner").accept(unit.state)
        else:
            station.add(lane, unit.state)
        unit.queue_free())
    return true

func _wobble() -> void:
    var tw := create_tween()
    tw.tween_property($Button, "position:y", $Button.position.y - 0.01, 0.05)
    tw.tween_property($Button, "position:y", $Button.position.y, 0.08)
