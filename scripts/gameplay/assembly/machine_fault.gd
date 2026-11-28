extends Node3D
## Breakdowns in the Assembly Works (level-4-assembly.md: PATCH repairs the tester, the
## balancer and the stand). Each use may break the machine (fault_chance): a test, a
## battery reaching the balancer full, a stand run. One machine is down at a time and
## refuses work until PATCH has worked it off (repair_time; group "fault", the same
## contract as the Hall's jam and the Refinery's leak) or the player clears it by
## clicking the sparks (manual_clear per click). Machines are found by group
## "machine_<name>". Child "Spark" (with an Area3D) hangs over the broken machine.

signal jam_changed(on: bool)

const NAMES := {&"tester": "UI_MACHINE_TESTER", &"balancer": "UI_MACHINE_BALANCER", &"stand": "UI_MACHINE_STAND"}

var jammed := false
var repairing := false
var machine := &""
var repair_spot := Vector3.ZERO
var _left := 0.0
var _g: Node
var _rng := RandomNumberGenerator.new()

func setup(gameplay: Node) -> void:
    _g = gameplay
    add_to_group("fault")
    add_to_group("status_lines")
    _rng.randomize()
    $Spark.visible = false

func is_down(m: StringName) -> bool:
    return jammed and machine == m

## Roll for a breakdown after a use of machine `m`.
func maybe_break(m: StringName) -> void:
    if jammed or _g.flow.locked or _rng.randf() >= GradeRules.value(_g.shift, &"fault_chance", 0.05):
        return
    var node: Node3D = get_tree().get_first_node_in_group("machine_" + m)
    if node == null:
        return
    jammed = true
    machine = m
    _left = 1.0
    $Spark.global_position = node.global_position + Vector3(0, 0.18, 0)
    $Spark.visible = true
    var at: Vector3 = get_parent().to_local(node.global_position)   # PATCH rolls along the bench
    repair_spot = Vector3(clampf(at.x, -0.9, 0.95), 0.8, clampf(at.z - 0.25, -0.45, 0.3))
    Sound.play(&"jam")
    EventLog.log_event("fault", {"machine": m})
    jam_changed.emit(true)

func on_press(_collider: Node, _point: Vector3) -> void:
    if jammed:
        Sound.play(&"rattle")
        _work(GradeRules.value(_g.shift, &"manual_clear", 0.1))

func set_hover(on: bool, _collider: Node) -> void:
    Highlight.set_on($Spark, on and jammed)

func status_lines() -> Array[String]:
    var out: Array[String] = []
    if jammed:
        out.append(tr("UI_FAULT_AUTO" if GradeRules.has(_g.shift, &"patch_auto") else "UI_FAULT").format({"machine": tr(NAMES[machine])}))
    return out

func _process(delta: float) -> void:
    if _g == null or not jammed:
        return
    if repairing:
        _work(delta / GradeRules.value(_g.shift, &"repair_time", 8.0))
    $Spark.rotation_degrees.y += delta * 500.0

func _work(amount: float) -> void:
    _left -= amount
    if _left > 0.001:
        return
    jammed = false
    machine = &""
    $Spark.visible = false
    Sound.play(&"repair")
    jam_changed.emit(false)
