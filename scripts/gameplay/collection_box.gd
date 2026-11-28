extends Node3D
## The collection box (room N, right of the tray). Holds up to GradeRules.box_capacity
## pieces in GradeState.box; when full, an extra piece bounces back into the tray a
## little dirtier (level-1-room.md). With auto-unload, a full box is handed in by
## itself (the Collector's lever). While the box is away at E (the Collector's
## HatchBox trip) it is gone from N and takes nothing. Built in code: it grows with
## its capacity (bigger boxes look bigger) and shows its fill as stacked cubes. The
## "Opening" Area3D lets the hand find it.

const OVERFLOW_DIRT := 0.15
const CUBE := 0.05
const BASE := Vector3(0.26, 0.14, 0.2)   ## Size at the base capacity.
const GROW := 0.012                      ## Size factor per extra piece of capacity.
const COLOR := Color(0.72, 0.6, 0.42)

var _g: Node
var _cubes: Array[MeshInstance3D] = []
var _built_cap := -1
var _shell: Node3D

func setup(gameplay: Node) -> void:
    _g = gameplay
    add_to_group("collection_box")

func away() -> bool:
    var hb := get_tree().get_first_node_in_group("hatch_box")
    return hb != null and hb.trip.away()

func is_full() -> bool:
    return away() or _g.shift.box.size() >= GradeRules.box_capacity(_g.shift)

## Take a released piece node; true when it went in.
func accept(piece: RigidBody3D) -> bool:
    if away():
        get_tree().get_first_node_in_group("tray").drop(piece)
        return false
    if is_full():
        piece.state.contamination = minf(1.0, piece.state.contamination + OVERFLOW_DIRT)
        get_tree().get_first_node_in_group("tray").drop(piece)
        _g.flow.event("box_full")
        return false
    _g.shift.box.append(piece.state)
    piece.queue_free()
    Sound.play(&"plop")
    if is_full():
        _g.flow.event("box_full")
        if GradeRules.has(_g.shift, &"auto_unload"):
            get_tree().get_first_node_in_group("collector").pull(true)
    return true

func _process(_delta: float) -> void:
    if _g == null:
        return
    visible = not away()
    var cap := GradeRules.box_capacity(_g.shift)
    if cap != _built_cap and (_g.rig.current != GameEnums.Compass.N or _built_cap < 0 or not visible):
        _build(cap)   # installed out of sight: it is simply bigger when you look back
    var n: int = _g.shift.box.size() if visible else 0
    while _cubes.size() < n:
        var c := MeshInstance3D.new()
        c.mesh = BoxMesh.new()
        c.mesh.size = Vector3.ONE * CUBE
        var i := _cubes.size()
        c.position = Vector3((i % 4 - 1.5) * CUBE * 1.2, CUBE * (0.6 + floorf(i / 8.0)), (float(i / 4 % 2) - 0.5) * CUBE * 1.2)
        add_child(c)
        _cubes.append(c)
    while _cubes.size() > n:
        _cubes.pop_back().queue_free()

func _build(cap: int) -> void:
    _built_cap = cap
    if _shell != null:
        _shell.queue_free()
    _shell = Node3D.new()
    add_child(_shell)
    var s := BASE * (1.0 + GROW * maxf(cap - _g.shift.def.box_capacity, 0))
    var mat := StandardMaterial3D.new()
    mat.albedo_color = COLOR
    for part in [[Vector3(s.x, 0.01, s.z), Vector3(0, 0.005, 0)],
            [Vector3(s.x, s.y, 0.01), Vector3(0, s.y / 2, -s.z / 2)], [Vector3(s.x, s.y, 0.01), Vector3(0, s.y / 2, s.z / 2)],
            [Vector3(0.01, s.y, s.z), Vector3(-s.x / 2, s.y / 2, 0)], [Vector3(0.01, s.y, s.z), Vector3(s.x / 2, s.y / 2, 0)]]:
        var m := MeshInstance3D.new()
        m.mesh = BoxMesh.new()
        m.mesh.size = part[0]
        m.mesh.material = mat
        m.position = part[1]
        _shell.add_child(m)
    var area := Area3D.new()
    area.name = "Opening"
    var shape := CollisionShape3D.new()
    shape.shape = BoxShape3D.new()
    shape.shape.size = s + Vector3(0.04, 0.06, 0.04)
    shape.position = Vector3(0, s.y / 2 + 0.02, 0)
    area.add_child(shape)
    _shell.add_child(area)
