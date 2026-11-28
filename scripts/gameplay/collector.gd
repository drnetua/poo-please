extends Node3D
## The Collector (room E): pull the lever (never a button, glossary rule) to hand in
## the box. The machine works for GradeDef.handin_seconds with the camera shaking,
## then pays (Economy) and prints the report on its monitor (M1.5). Part-full boxes
## are accepted; an empty box is refused. The box must first be put in the hatch
## (child "HatchBox"). Children: "Lever" (with an Area3D), "Monitor" (Label3D), "HatchBox".

const LEVER_ANGLE := 50.0

var busy := false
var _g: Node

func setup(gameplay: Node) -> void:
    _g = gameplay
    add_to_group("machines")
    add_to_group("collector")
    $Monitor.text = ""

func on_press(_collider: Node, _point: Vector3) -> void:
    pull()

func set_hover(on: bool, _collider: Node) -> void:
    Highlight.set_on($Lever, on)

func _wobble() -> void:
    var tw := create_tween()
    tw.tween_property($Lever, "rotation_degrees:z", 8.0, 0.06)
    tw.tween_property($Lever, "rotation_degrees:z", -6.0, 0.08)
    tw.tween_property($Lever, "rotation_degrees:z", 0.0, 0.08)

## Pull the lever; false when refused (busy, nothing to hand in, or the box is not in
## the hatch yet — the lever wobbles). Auto-unload pulls it too (auto = true): it
## inserts the box itself, runs whatever the player is doing, and the camera shakes
## only when the player is looking at the Collector.
func pull(auto: bool = false) -> bool:
    if busy or _g.shift.box.is_empty() or _g.flow.locked:
        return false
    if not auto and _g.is_busy():
        return false
    if auto:
        $HatchBox.insert(true)
    if not $HatchBox.trip.can_pull():
        _wobble()
        return false
    busy = true
    Sound.play(&"lever")
    Sound.play(&"rumble")
    if not auto or _g.rig.current == GameEnums.Compass.E:
        _g.rig.shake(1.0)
    var lever: Node3D = $Lever
    var tw := create_tween()
    tw.tween_property(lever, "rotation_degrees:z", LEVER_ANGLE, 0.15)
    tw.tween_property(lever, "rotation_degrees:z", 0.0, 0.4)
    get_tree().create_timer(GradeRules.handin_seconds(_g.shift)).timeout.connect(_finish)
    return true

func _finish() -> void:
    var r := Economy.hand_in_box(_g.shift)
    $Monitor.text = tr("MGMT_1_5").format({
        "samples": r.samples,
        "quality": roundi(r.quality * 100.0),
        "penalty": roundi(r.penalty),
        "payout": roundi(r.payout)})
    if _g.rig.current == GameEnums.Compass.E:
        _g.rig.shake(0.4)
    Sound.play(&"hatch")
    $HatchBox.give_back()
    busy = false
    _g.flow.on_hand_in(r)
