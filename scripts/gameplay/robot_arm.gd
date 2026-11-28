extends Node3D
## The robotic arm (room N, left of the tray; level-1-room.md: automation). Appears
## once bought. Each click winds it by GradeDef.arm_wind_step seconds (up to
## arm_wind_max); while wound it moves one tray piece into the box every
## GradeRules.arm_interval seconds, uncleaned, so cleaning by hand still pays.
## A full box makes it wait (the spring still runs down). Children: "Swing" (the arm,
## swung per move) and "Key" (the wind key, spins while wound).

const SWING_DEG := 70.0
const KEY_SPIN := 360.0   ## Degrees per second while wound.

var busy := false   ## Never blocks turning.
var _g: Node
var _t := 0.0

func setup(gameplay: Node) -> void:
    _g = gameplay
    Clock.tick.connect(_on_tick)

func on_press(_collider: Node, _point: Vector3) -> void:
    wind()

## Add one wind step; false when the arm isn't owned.
func wind() -> bool:
    if not GradeRules.has(_g.shift, &"arms"):
        return false
    var def: GradeDef = _g.shift.def
    _g.shift.arm_wind = minf(def.arm_wind_max, _g.shift.arm_wind + def.arm_wind_step)
    return true

func _process(delta: float) -> void:
    if _g == null:
        return
    visible = GradeRules.has(_g.shift, &"arms")
    if visible and _g.shift.arm_wind > 0.0:
        $Key.rotate_z(deg_to_rad(KEY_SPIN) * delta)

func _on_tick(delta: float) -> void:
    if not visible or _g.flow.locked or _g.shift.arm_wind <= 0.0:
        return
    _g.shift.arm_wind = maxf(0.0, _g.shift.arm_wind - delta)
    _t += delta
    if _t < GradeRules.arm_interval(_g.shift):
        return
    _t = 0.0
    var box: Node = get_tree().get_first_node_in_group("collection_box")
    var pieces: Array = get_parent().get_node("Tray").pieces()
    if box == null or box.is_full() or pieces.is_empty():
        return
    var tw := create_tween()
    tw.tween_property($Swing, "rotation_degrees:y", -SWING_DEG, 0.2)
    tw.tween_property($Swing, "rotation_degrees:y", 0.0, 0.3)
    box.accept(pieces[0])
