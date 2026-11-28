extends Node3D
## The cell rack (room N, level-4-assembly.md): Energy Cells from the Refineries arrive
## at the grade's inflow, up to rack_capacity; the flow waits, nothing is lost. Click a
## cell to lift it; click the rack with a cell in hand to put it back. Tested cells
## show their class colour and charge (CellLook), so like can be matched with like.
## Four cells wait when the director arrives. With sorting bins ("sort_bins") tested
## cells stand ordered by charge. Children: "Grip" (Area3D over the rack), "Cells"
## (built here, a row of COLUMNS per shelf).

const COLUMNS := 5
const STEP := Vector3(0.05, 0.085, 0.0)
const FIRST_CELLS := 4

var _g: Node
var _due := 0.0
var _rng := RandomNumberGenerator.new()
var _shown := -1

func setup(gameplay: Node) -> void:
    _g = gameplay
    _rng.randomize()
    if not _g.shift.seen.has("start"):
        for i in FIRST_CELLS:
            _g.shift.cells.append(AssemblyRules.roll_cell(_rng, _g.shift))
    Clock.tick.connect(_on_tick)

func on_press(collider: Node, point: Vector3) -> void:
    var carry := get_tree().get_first_node_in_group("carry")
    if carry.holding():
        _g.shift.cells.append(carry.give())
        Sound.play(&"click_test")
        return
    var i := collider.get_parent().name.to_int() if collider.name == "Pick" else _nearest(point)
    if i < 0:
        _wobble()
    else:
        carry.take(_g.shift.cells.pop_at(i))

## The cell closest to the click's ray (-1 when the rack is empty): the ray enters
## the rack's Grip box in front of the cells, so the nearest one along it is meant.
func _nearest(point: Vector3) -> int:
    var dir: Vector3 = (point - _g.camera().global_position).normalized()
    var best := -1
    var best_d := INF
    for c in $Cells.get_children():
        var to: Vector3 = c.global_position + Vector3(0, CellLook.HEIGHT / 2.0, 0) - point
        var d: float = (to - dir * to.dot(dir)).length()
        if d < best_d:
            best_d = d
            best = c.name.to_int()
    return best

func set_hover(on: bool, _collider: Node) -> void:
    Highlight.set_on($Cells, on)

func _on_tick(delta: float) -> void:
    if _g.flow.locked:
        return
    _due += delta * GradeRules.inflow(_g.shift) / 60.0
    while _due >= 1.0:
        _due -= 1.0
        if _g.shift.cells.size() < AssemblyRules.rack_capacity(_g.shift):
            _g.shift.cells.append(AssemblyRules.roll_cell(_rng, _g.shift))

func _process(_delta: float) -> void:
    if _g == null:
        return
    if GradeRules.has(_g.shift, &"sort_bins") and not _g.flow.locked:
        AssemblyRules.sort_rack(_g.shift.cells)
    if _shown == _g.shift.cells.hash():
        return
    _shown = _g.shift.cells.hash()
    for c in $Cells.get_children():
        $Cells.remove_child(c)   # free the names now: a cell's name is its index
        c.queue_free()
    for i in _g.shift.cells.size():
        var n := CellLook.make(_g.shift.cells[i], str(i), true)
        n.position = Vector3((i % COLUMNS) * STEP.x, (i / COLUMNS) * STEP.y, 0.0)
        $Cells.add_child(n)

func _wobble() -> void:
    var tw := create_tween()
    tw.tween_property(self, "rotation_degrees:y", 3.0, 0.05)
    tw.tween_property(self, "rotation_degrees:y", 0.0, 0.08)
