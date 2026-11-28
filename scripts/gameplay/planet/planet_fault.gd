extends Node3D
## Breakdowns on the Planet (level-5-planet.md: PATCH repairs trucks, ships, port
## cranes). Each send may break one (fault_chance): a truck (one fewer on the road), a
## ship (one fewer at sea) or the crane at the port it used (transfers take three
## times as long) — GradeState.broken, read by PlanetRules. One is down at a time until
## PATCH has worked it off (repair_time; group "fault", the same contract as the
## other grades) or the player clears it by clicking the sparks on the board
## (manual_clear per click). Child "Spark" (with an Area3D) hangs over the place on
## the board: the Works for a truck, the citadel for a ship, the port for a crane.

signal jam_changed(on: bool)

const NAMES := {&"truck": "UI_MACHINE_TRUCK", &"ship": "UI_MACHINE_SHIP", &"crane": "UI_MACHINE_CRANE"}
const SPOTS := {&"truck": &"works", &"ship": &"citadel"}

var jammed := false
var repairing := false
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

## Roll for a breakdown after a send through `port`.
func maybe_break(port: StringName) -> void:
    if jammed or _g.flow.locked or _rng.randf() >= GradeRules.value(_g.shift, &"fault_chance", 0.05):
        return
    var kind: StringName = [&"truck", &"ship", &"crane"][_rng.randi() % 3]
    var place := get_parent().get_node_or_null("Board/Places/" + String(SPOTS.get(kind, port))) as Node3D
    if place == null:
        return
    jammed = true
    _g.shift.broken = kind
    _left = 1.0
    $Spark.global_position = place.global_position + Vector3(0, 0.1, 0)
    $Spark.visible = true
    var at: Vector3 = get_parent().to_local(place.global_position)   # PATCH rolls along the table
    repair_spot = Vector3(clampf(at.x, -0.7, 0.75), 0.8, clampf(at.z - 0.2, -0.45, 0.2))
    Sound.play(&"jam")
    EventLog.log_event("fault", {"machine": kind})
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
        out.append(tr("UI_FAULT_AUTO" if GradeRules.has(_g.shift, &"patch_auto") else "UI_FAULT").format(
            {"machine": tr(NAMES[_g.shift.broken])}))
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
    _g.shift.broken = &""
    $Spark.visible = false
    Sound.play(&"repair")
    jam_changed.emit(false)
