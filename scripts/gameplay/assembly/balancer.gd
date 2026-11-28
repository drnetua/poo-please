extends Node3D
## The balancer (room N, level-4-assembly.md): a full frame's charges are evened out
## at the rate set on the drag dial (child "Dial", drag_dial.gd, 0 = off). A higher
## rate is faster but loses more capacity (AssemblyRules.balance_step): time against
## class, and fine balancing by hand is the way to class A. It stops by itself once the
## line is level. With "auto_balance" it runs by itself at AUTO_RATE while the dial is
## at 0, but only up to AssemblyRules.auto_target (below A). Each full frame may break
## it (MachineFault). Children: "Dial", "Lamp" (lit while balancing).

const TICK := 0.3   ## Seconds between balancer ticks (sound).
const LEVEL := 0.999
const AUTO_RATE := 0.6

var balancing := false
var _g: Node
var _tick := 0.0
var _was_full := false

func setup(gameplay: Node) -> void:
    _g = gameplay
    add_to_group("machine_balancer")
    add_to_group("balancer")

## The rate in use: the hand's dial, else the automatic balancer's.
func rate() -> float:
    if $Dial.value > 0.01:
        return $Dial.value
    if GradeRules.has(_g.shift, &"auto_balance") and AssemblyRules.stability(_g.shift.frame) < AssemblyRules.auto_target(_g.shift):
        return AUTO_RATE
    return 0.0

func _process(delta: float) -> void:
    if _g == null:
        return
    var f: Array = _g.shift.frame
    var full: bool = AssemblyRules.is_full(f) and _g.shift.stand == &""
    if full and not _was_full:
        get_tree().get_first_node_in_group("fault").maybe_break(&"balancer")
    _was_full = full
    var down: bool = get_tree().get_first_node_in_group("fault").is_down(&"balancer")
    balancing = full and not down and not _g.flow.locked and rate() > 0.01 and AssemblyRules.stability(f) < LEVEL
    $Lamp.visible = balancing
    if not balancing:
        return
    AssemblyRules.apply_charges(f, AssemblyRules.balance_step(f, rate(), delta, _g.shift))
    _tick += delta
    if _tick >= TICK:
        _tick = 0.0
        Sound.play(&"click_test")
