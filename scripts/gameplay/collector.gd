extends Node3D
## The Collector (room E): pull the lever (never a button, glossary rule) to hand in
## the box. The machine works for GradeDef.handin_seconds with the camera shaking,
## then pays (Economy) and prints the report on its monitor (M1.5). Part-full boxes
## are accepted; an empty box is refused. Children: "Lever" (with an Area3D), "Monitor"
## (Label3D).

const LEVER_ANGLE := 50.0

var busy := false
var _g: Node

func setup(gameplay: Node) -> void:
    _g = gameplay
    add_to_group("machines")
    $Monitor.text = ""

func on_press(_collider: Node) -> void:
    pull()

## Pull the lever; false when refused (busy or nothing to hand in).
func pull() -> bool:
    if busy or _g.is_busy() or _g.shift.box.is_empty():
        return false
    busy = true
    _g.rig.shake(1.0)
    var lever: Node3D = $Lever
    var tw := create_tween()
    tw.tween_property(lever, "rotation_degrees:z", LEVER_ANGLE, 0.15)
    tw.tween_property(lever, "rotation_degrees:z", 0.0, 0.4)
    get_tree().create_timer(_g.shift.def.handin_seconds).timeout.connect(_finish)
    return true

func _finish() -> void:
    var r := Economy.hand_in_box(_g.shift)
    $Monitor.text = tr("MGMT_1_5").format({
        "samples": r.samples,
        "quality": roundi(r.quality * 100.0),
        "penalty": roundi(r.penalty),
        "payout": roundi(r.payout)})
    _g.rig.shake(0.4)
    busy = false
    _g.flow.on_hand_in(r)
