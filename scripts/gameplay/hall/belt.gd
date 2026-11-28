extends Node3D
## The Hall belt (room N). Containers arrive from the habitats at HallRules.inflow and
## ride toward the stopper at belt_speed, queuing behind it: the flow waits, nothing
## is lost (glossary rule 9). The front container sits on the scanner at STOP_X.

const UNIT := preload("res://scripts/gameplay/hall/hall_unit.gd")
const START_X := -1.0
const STOP_X := 0.0
const GAP := 0.16
const MAX_UNITS := 7
const HEIGHT := 0.07

var units: Array[Node3D] = []
var _g: Node
var _due := 0.0
var _rng := RandomNumberGenerator.new()

func setup(gameplay: Node) -> void:
    _g = gameplay
    add_to_group("belt")
    _rng.randomize()
    Clock.tick.connect(_on_tick)
    spawn.call_deferred()

## The container waiting at the stopper, or null.
func front() -> Node3D:
    if units.is_empty() or units[0].position.x < STOP_X - 0.005:
        return null
    return units[0]

func take_front() -> Node3D:
    var u := front()
    if u != null:
        units.pop_front()
    return u

## A new container from a habitat (or one coming back from Cleaning).
func spawn(piece: PieceState = null) -> Node3D:
    var u: Node3D = UNIT.new()
    var src: SourceDef = _g.shift.def.source
    u.state = piece if piece != null else PieceState.roll(_rng, GradeRules.quality_mean(_g.shift),
        GradeRules.start_contamination(_g.shift), src.quality_spread)
    add_child(u)
    u.position = Vector3(START_X, HEIGHT, 0)
    units.append(u)
    return u

func _on_tick(delta: float) -> void:
    if _g.flow.locked:
        return
    _due += delta * HallRules.inflow(_g.shift) / 60.0
    while _due >= 1.0:
        _due -= 1.0
        if units.size() < MAX_UNITS:
            spawn()

func _process(delta: float) -> void:
    if _g == null:
        return
    var step: float = GradeRules.value(_g.shift, &"belt_speed", 0.25) * delta
    for i in units.size():
        var target := STOP_X - i * GAP
        units[i].position.x = minf(target, units[i].position.x + step)
