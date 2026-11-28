extends Node3D
## The collection box (room N, right of the tray). Holds up to GradeRules.box_capacity
## pieces in GradeState.box; when full, an extra piece bounces back into the tray a
## little dirtier (level-1-room.md). With auto-unload, a full box is handed in by
## itself (the Collector's lever). Shows its fill as stacked cubes. Needs an Area3D
## child covering the opening so the hand can find it.

const OVERFLOW_DIRT := 0.15
const CUBE := 0.05

var _g: Node
var _cubes: Array[MeshInstance3D] = []

func setup(gameplay: Node) -> void:
    _g = gameplay
    add_to_group("collection_box")

func is_full() -> bool:
    return _g.shift.box.size() >= GradeRules.box_capacity(_g.shift)

## Take a released piece node; true when it went in.
func accept(piece: RigidBody3D) -> bool:
    if is_full():
        piece.state.contamination = minf(1.0, piece.state.contamination + OVERFLOW_DIRT)
        get_tree().get_first_node_in_group("tray").drop(piece)
        _g.flow.event("box_full")
        return false
    _g.shift.box.append(piece.state)
    piece.queue_free()
    if is_full():
        _g.flow.event("box_full")
        if GradeRules.has(_g.shift, &"auto_unload"):
            get_tree().get_first_node_in_group("collector").pull(true)
    return true

func _process(_delta: float) -> void:
    if _g == null:
        return
    var n: int = _g.shift.box.size()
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
