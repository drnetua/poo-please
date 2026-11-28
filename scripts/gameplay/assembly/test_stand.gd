extends Node3D
## The test stand (room E, level-4-assembly.md). Click it with a full frame at N: the
## battery slides over on the rail and is tested under load (stand_time, a low hum).
## Passed (AssemblyRules.stand_passes): it waits for SEAL. Failed: nothing is destroyed;
## the frame comes back and its cells return to the rack, the defective one still among
## them to be found. The first failure fires "first_failure" (M4.4, PATCH 4.5).
## GradeState.stand: "" → testing → passed (→ sealed by the seal station).
## With "auto_stand" (continuous testing) a full frame that is not being balanced
## goes by itself after AUTO_DELAY. Each run may break the stand (MachineFault).
## Children: "Stand" (Area3D), "Battery" (shown while a battery is here), "Lamp".

const SLIDE := 0.6       ## Seconds on the rail.
const RAIL := -0.5       ## Where the battery comes in from (local z).
const AUTO_DELAY := 1.5

var _g: Node
var _auto_t := 0.0

func setup(gameplay: Node) -> void:
    _g = gameplay
    add_to_group("test_stand")
    add_to_group("machine_stand")

func _fault() -> Node:
    return get_tree().get_first_node_in_group("fault")

func on_press(_collider: Node, _point: Vector3) -> void:
    if not start():
        var tw := create_tween()
        tw.tween_property(self, "rotation_degrees:y", 3.0, 0.05)
        tw.tween_property(self, "rotation_degrees:y", 0.0, 0.08)

## Take the full frame onto the stand and test it (false when refused).
func start() -> bool:
    if _g.flow.locked or _g.shift.stand != &"" or not AssemblyRules.is_full(_g.shift.frame):
        return false
    if _fault().is_down(&"stand"):
        _g.flow.say(tr("UI_FAULT").format({"machine": tr("UI_MACHINE_STAND")}))
        return false
    _g.shift.stand = &"testing"
    Sound.play(&"whoosh")
    var b: Node3D = $Battery
    b.position.z = RAIL
    create_tween().tween_property(b, "position:z", 0.0, SLIDE)
    Sound.play(&"stand_hum")
    get_tree().create_timer(SLIDE + GradeRules.value(_g.shift, &"stand_time", 3.0)).timeout.connect(_result)
    return true

func _result() -> void:
    if _g.shift.stand != &"testing":
        return
    var f: Array = _g.shift.frame
    var passed := AssemblyRules.stand_passes(f, _g.shift)
    EventLog.log_event("stand", {"passed": passed, "stability": AssemblyRules.stability(f)})
    _fault().maybe_break(&"stand")
    if passed:
        _g.shift.stand = &"passed"
        Sound.play(&"chime")
        _g.flow.say(tr("UI_TEST_PASSED"))
        return
    _g.shift.cells.append_array(AssemblyRules.cells_in(f))   # back on the rack; may run over
    for i in f.size():
        f[i] = {}
    _g.shift.stand = &""
    Sound.play(&"jam")
    if _g.shift.seen.has("first_failure"):
        _g.flow.say(tr("UI_TEST_FAILED"))
    _g.flow.event("first_failure")

func set_hover(on: bool, _collider: Node) -> void:
    Highlight.set_on($Stand, on)

func _process(delta: float) -> void:
    if _g == null:
        return
    _auto(delta)
    $Battery.visible = _g.shift.stand != &""
    $Lamp.visible = _g.shift.stand == &"passed" or _g.shift.stand == &"sealed"

func _auto(delta: float) -> void:
    var ready: bool = GradeRules.has(_g.shift, &"auto_stand") and _g.shift.stand == &"" \
        and AssemblyRules.is_full(_g.shift.frame) and not get_tree().get_first_node_in_group("balancer").balancing
    _auto_t = _auto_t + delta if ready else 0.0
    if _auto_t >= AUTO_DELAY:
        _auto_t = 0.0
        start()
