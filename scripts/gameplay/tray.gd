extends Node3D
## The litter tray (room N). Pieces drop in from above at the grade's inflow
## (pieces per minute, GradeRules), up to the tray's capacity lying in it. A press on
## the sand goes to the hand (a scoop digs there). Children: StaticBody3D floor and
## walls, and a "Hand" node (with its "Scoop").

const PIECE := preload("res://scripts/gameplay/piece.gd")
const SIZE := Vector2(0.6, 0.36)   ## Inner floor, metres (x, z).
const DROP_HEIGHT := 0.35

var _g: Node
var _due := 0.0
var _rng := RandomNumberGenerator.new()

func setup(gameplay: Node) -> void:
    _g = gameplay
    add_to_group("tray")
    _rng.randomize()
    Clock.tick.connect(_on_tick)
    spawn.call_deferred()   # the first one is already waiting (parent still building)

## Pieces lying in the tray (not those held or carried).
func pieces() -> Array:
    var held: Array = $Hand.holding()
    return get_children().filter(func(c: Node) -> bool: return c is RigidBody3D and not c in held)

func on_press(_collider: Node, point: Vector3) -> void:
    $Hand.press(null, point)

func _on_tick(delta: float) -> void:
    if _g.flow.locked:
        return
    _due += delta * GradeRules.inflow(_g.shift) / 60.0
    while _due >= 1.0:
        _due -= 1.0
        if pieces().size() < GradeRules.tray_capacity(_g.shift):
            spawn()

func spawn() -> RigidBody3D:
    var p: RigidBody3D = PIECE.new()
    p.state = PieceState.roll(_rng, GradeRules.quality_mean(_g.shift), GradeRules.start_contamination(_g.shift))
    p.hand = $Hand
    add_child(p)
    drop(p)
    return p

## Put a piece back in the tray from above (new, overflow or dropped).
func drop(p: RigidBody3D) -> void:
    p.freeze = false
    p.linear_velocity = Vector3.ZERO
    p.global_position = to_global(Vector3(
        _rng.randf_range(-SIZE.x, SIZE.x) * 0.4, DROP_HEIGHT, _rng.randf_range(-SIZE.y, SIZE.y) * 0.4))
