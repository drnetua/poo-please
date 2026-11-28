extends Node3D
## The Hall belt (room N). Containers arrive from the habitats at HallRules.inflow and
## ride toward the stopper at belt_speed, queuing behind it up to belt_buffer: the
## flow waits, nothing is lost (glossary rule 9). The front container sits on the
## scanner at STOP_X. Past SHOWN units the queue waits in the buffer hopper, unseen.
## A jam stops the belt until it is worked off: by PATCH (repair_time) or by the
## player clicking the jammed container (manual_clear per click — hands help).
## Child "JamLamp" (any VisualInstance3D) shows while jammed.

signal jam_changed(on: bool)

const UNIT := preload("res://scripts/gameplay/hall/hall_unit.gd")
const START_X := -1.0
const STOP_X := 0.0
const GAP := 0.16
const SHOWN := 7
const HEIGHT := 0.07
const REPAIR_SPOT := Vector3(-0.16, 0.8, -0.3)   ## Where PATCH stands to clear a jam.

var units: Array[Node3D] = []
var jammed := false
var repairing := false   ## PATCH is at the jam, working it off.
var repair_spot := REPAIR_SPOT
var _jam_left := 0.0     ## Work left on the jam, 1 = a whole jam.
var _g: Node
var _due := 0.0
var _rng := RandomNumberGenerator.new()

func setup(gameplay: Node) -> void:
    _g = gameplay
    add_to_group("belt")
    add_to_group("fault")   # PATCH repairs it
    _rng.randomize()
    Clock.tick.connect(_on_tick)
    $JamLamp.visible = false
    spawn.call_deferred()

## The container waiting at the stopper, or null (also null while jammed).
func front() -> Node3D:
    if jammed or units.is_empty() or units[0].position.x < STOP_X - 0.005:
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

func buffer() -> int:
    return int(GradeRules.value(_g.shift, &"belt_buffer", 7.0))

## Roll for a jam after a release (jam_chance per container).
func maybe_jam() -> void:
    if not jammed and _rng.randf() < GradeRules.value(_g.shift, &"jam_chance", 0.04):
        jam()

func jam() -> void:
    jammed = true
    _jam_left = 1.0
    $JamLamp.visible = true
    Sound.play(&"jam")
    if not units.is_empty():
        units[0].rotation_degrees.z = 18.0
    jam_changed.emit(true)

## The player works the jam by hand (a click on the jammed container).
func clear_by_hand() -> void:
    if jammed:
        Sound.play(&"rattle")
        _work(GradeRules.value(_g.shift, &"manual_clear", 0.1))

func _work(amount: float) -> void:
    _jam_left -= amount
    if _jam_left > 0.001:   # ten clicks of 0.1 leave a float crumb
        return
    jammed = false
    $JamLamp.visible = false
    if not units.is_empty():
        units[0].rotation_degrees.z = 0.0
    jam_changed.emit(false)

func _on_tick(delta: float) -> void:
    if _g.flow.locked:
        return
    _due += delta * HallRules.inflow(_g.shift) / 60.0
    while _due >= 1.0:
        _due -= 1.0
        if units.size() < buffer():
            spawn()

func _process(delta: float) -> void:
    if _g == null:
        return
    if jammed:
        if repairing:
            _work(delta / GradeRules.value(_g.shift, &"repair_time", 8.0))
        return
    var step: float = GradeRules.value(_g.shift, &"belt_speed", 0.25) * delta
    for i in units.size():
        var target := maxf(STOP_X - i * GAP, START_X)
        units[i].position.x = minf(target, units[i].position.x + step)
        units[i].visible = i < SHOWN
