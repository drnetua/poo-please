extends Node3D
## The balancer (room N, level-4-assembly.md): a full frame's charges are evened out
## at the rate set on the drag dial (child "Dial", drag_dial.gd, 0 = off). A higher
## rate is faster but loses more capacity (AssemblyRules.balance_step): time against
## class, and fine balancing by hand is the way to class A. It stops by itself once the
## line is level. Children: "Dial", "Lamp" (lit while balancing).

const TICK := 0.3   ## Seconds between balancer ticks (sound).
const LEVEL := 0.999

var balancing := false
var _g: Node
var _tick := 0.0

func setup(gameplay: Node) -> void:
    _g = gameplay

func rate() -> float:
    return $Dial.value

func _process(delta: float) -> void:
    if _g == null:
        return
    var f: Array = _g.shift.frame
    balancing = not _g.flow.locked and _g.shift.stand == &"" and rate() > 0.01 \
        and AssemblyRules.is_full(f) and AssemblyRules.stability(f) < LEVEL
    $Lamp.visible = balancing
    if not balancing:
        return
    AssemblyRules.apply_charges(f, AssemblyRules.balance_step(f, rate(), delta, _g.shift))
    _tick += delta
    if _tick >= TICK:
        _tick = 0.0
        Sound.play(&"click_test")
