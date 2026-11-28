extends Node3D
## The stopper (room N): click it to release the container at the front down the
## diverter's lane. Premium/Standard land in their crate at E (refused with a wobble
## if that crate is full or sealed); Cleaning goes to the cleaner. Every release may
## jam the belt (jam_chance). With "auto_release" (the powered diverter) it releases
## by itself every release_time; with "auto_sort" it first throws the diverter to the
## lane the scan reading calls for (and waits for a scan).
## Children: "Button" (mesh with an Area3D).

const TRAVEL := 0.6
const ENDS := {&"premium": Vector3(0.45, 0.0, -0.55), &"standard": Vector3(0.7, 0.0, -0.55),
    &"cleaning": Vector3(0.95, 0.0, -0.3)}

var _g: Node
var _auto_t := 0.0

func setup(gameplay: Node) -> void:
    _g = gameplay
    add_to_group("stopper")

func on_press(_collider: Node, _point: Vector3) -> void:
    release()

func set_hover(on: bool, _collider: Node) -> void:
    Highlight.set_on($Button, on)

## Send the front container; false when there is none or its crate can't take it.
func release(quiet: bool = false) -> bool:
    var belt := get_tree().get_first_node_in_group("belt")
    var lane: StringName = get_tree().get_first_node_in_group("diverter").lane
    var station := get_tree().get_first_node_in_group("dispatch_station")
    if belt.front() == null or (lane != HallRules.CLEANING and not station.can_take(lane)):
        if not quiet:
            _wobble()
        return false
    var unit: Node3D = belt.take_front()
    Sound.play(&"belt")
    get_tree().call_group("hall_monitor", "on_release")
    var end: Vector3 = unit.global_position + ENDS[lane] - Vector3(belt.STOP_X, 0, 0)
    var tw := create_tween()
    tw.tween_property(unit, "global_position", end, TRAVEL)
    tw.tween_callback(func() -> void:
        if lane == HallRules.CLEANING:
            get_tree().get_first_node_in_group("cleaner").accept(unit.state)
        else:
            station.add(lane, unit.state)
        unit.queue_free())
    belt.maybe_jam()
    return true

func _process(delta: float) -> void:
    if _g == null or _g.flow.locked or not GradeRules.has(_g.shift, &"auto_release"):
        return
    _auto_t += delta
    if _auto_t < GradeRules.value(_g.shift, &"release_time", 2.0):
        return
    var front: Node3D = get_tree().get_first_node_in_group("belt").front()
    if front == null:
        return
    if GradeRules.has(_g.shift, &"auto_sort"):
        if not front.scanned:
            return
        get_tree().get_first_node_in_group("diverter").set_lane(HallRules.auto_lane(front.reading, _g.shift))
    _auto_t = 0.0
    release(true)

func _wobble() -> void:
    var tw := create_tween()
    tw.tween_property($Button, "position:y", $Button.position.y - 0.01, 0.05)
    tw.tween_property($Button, "position:y", $Button.position.y, 0.08)
