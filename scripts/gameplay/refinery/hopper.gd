extends Node3D
## The intake hopper (room N, level-3-plant.md). Crates from the Halls arrive at the
## grade's inflow, up to hopper_capacity: the flow waits, nothing is lost. Click it to
## pull a sample into the tray; it becomes the reactor's batch and its readings
## (mass, potential, contamination) show on the visor. Residue from poor runs
## (GradeState.box) is reprocessed first. Children: "Crates" (crate meshes shown one
## per waiting crate or residue).

var _g: Node
var _due := 0.0
var _rng := RandomNumberGenerator.new()

func setup(gameplay: Node) -> void:
    _g = gameplay
    add_to_group("hopper")
    _rng.randomize()
    if not _g.shift.seen.has("start"):
        _g.shift.hopper = 1   # the first crate is waiting when the manager arrives
    Clock.tick.connect(_on_tick)

func capacity() -> int:
    return int(GradeRules.value(_g.shift, &"hopper_capacity", 4.0))

func on_press(_collider: Node, _point: Vector3) -> void:
    if not load_reactor():
        _wobble()

## Put the next batch in the tray (false when the tray is busy or nothing waits).
func load_reactor() -> bool:
    var reactor := get_tree().get_first_node_in_group("reactor")
    if reactor.batch != null:
        return false
    var piece := take()
    if piece == null:
        return false
    reactor.load_batch(piece)
    Sound.play(&"rustle")
    return true

## The next waiting batch (residue first), or null.
func take() -> PieceState:
    if not _g.shift.box.is_empty():
        return _g.shift.box.pop_front()
    if _g.shift.hopper <= 0:
        return null
    _g.shift.hopper -= 1
    var src: SourceDef = _g.shift.def.source
    return PieceState.roll(_rng, GradeRules.quality_mean(_g.shift), GradeRules.start_contamination(_g.shift),
        src.quality_spread)

func set_hover(on: bool, _collider: Node) -> void:
    Highlight.set_on(self, on)

func _on_tick(delta: float) -> void:
    if _g.flow.locked:
        return
    _due += delta * GradeRules.inflow(_g.shift) / 60.0
    while _due >= 1.0:
        _due -= 1.0
        _g.shift.hopper = mini(_g.shift.hopper + 1, capacity())

func _process(_delta: float) -> void:
    if _g == null:
        return
    var crates := $Crates.get_children()
    for i in crates.size():
        crates[i].visible = i < _g.shift.hopper + _g.shift.box.size()

func _wobble() -> void:
    var tw := create_tween()
    tw.tween_property(self, "rotation_degrees:y", 3.0, 0.05)
    tw.tween_property(self, "rotation_degrees:y", 0.0, 0.08)
