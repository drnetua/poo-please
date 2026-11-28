extends Node3D
## The litter tray (room N). Pieces drop in from above ("Meow!") at the grade's inflow
## (pieces per minute, GradeRules), up to the tray's capacity lying in it. A press on
## the sand goes to the hand (a groove, or a scoop dig). Built in code at
## BASE x tray_scale, so a Tray step makes it bigger (rebuilt out of sight, seen on
## turning back); the sand takes the current filler's colour, changed by the
## FillerDrain moment. Children: "Hand" (with "Scoop"), "FillerDrain", "SandMarks".

const PIECE := preload("res://scripts/gameplay/piece.gd")
const BASE := Vector2(0.6, 0.36)   ## Inner floor at scale 1, metres (x, z).
const WALL := 0.02
const WALL_HEIGHT := 0.1
const SAND_TOP := 0.03             ## Local height of the sand surface.
const DROP_HEIGHT := 0.35
const TRAY_COLOR := Color(0.4, 0.55, 0.75)

var size := BASE
var sand: MeshInstance3D
var filler_pending := false        ## A filler was bought: play the drain on the next look.
var _g: Node
var _due := 0.0
var _rng := RandomNumberGenerator.new()
var _built_scale := -1.0
var _shell: Node3D
var _sand_mat := StandardMaterial3D.new()

func setup(gameplay: Node) -> void:
    _g = gameplay
    add_to_group("tray")
    _rng.randomize()
    _sand_mat.albedo_color = sand_color(GradeRules.sand_tint(_g.shift))
    _built_scale = GradeRules.tray_scale(_g.shift)
    _build.call_deferred(_built_scale)   # the parent is still building its children
    Clock.tick.connect(_on_tick)
    spawn.call_deferred()   # the first one is already waiting

func sand_color(index: int) -> Color:
    var colors: PackedColorArray = _g.shift.def.sand_colors
    return colors[index] if index >= 0 and index < colors.size() else Color(0.85, 0.78, 0.6)

## Pieces lying in the tray (not those held or carried).
func pieces() -> Array:
    var held: Array = $Hand.holding()
    return get_children().filter(func(c: Node) -> bool: return c is RigidBody3D and not c in held)

func on_press(_collider: Node, point: Vector3) -> void:
    $Hand.press(null, point)

func _process(_delta: float) -> void:
    if _g == null or sand == null:
        return
    var looking: bool = _g.rig.current == GameEnums.Compass.N and not _g.rig.busy
    var sc := GradeRules.tray_scale(_g.shift)
    if sc != _built_scale and not looking:
        _build(sc)
    if filler_pending and looking and not $FillerDrain.playing:
        filler_pending = false
        $FillerDrain.play(sand_color(GradeRules.sand_tint(_g.shift)))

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
    Sound.play(&"meow")
    return p

## Put a piece back in the tray from above (new, overflow or dropped).
func drop(p: RigidBody3D) -> void:
    p.freeze = false
    p.linear_velocity = Vector3.ZERO
    p.global_position = to_global(Vector3(
        _rng.randf_range(-size.x, size.x) * 0.4, DROP_HEIGHT, _rng.randf_range(-size.y, size.y) * 0.4))

func _build(scale_factor: float) -> void:
    _built_scale = scale_factor
    size = BASE * scale_factor
    if _shell != null:
        _shell.queue_free()
    _shell = Node3D.new()
    add_child(_shell)
    var body := StaticBody3D.new()
    _shell.add_child(body)
    var outer := size + Vector2(WALL, WALL) * 2.0
    var tray_mat := StandardMaterial3D.new()
    tray_mat.albedo_color = TRAY_COLOR
    _part(body, Vector3(outer.x, 0.02, outer.y), Vector3(0, 0.01, 0), tray_mat)
    for side in [-1.0, 1.0]:
        _part(body, Vector3(outer.x, WALL_HEIGHT, WALL), Vector3(0, WALL_HEIGHT / 2, side * (size.y + WALL) / 2), tray_mat)
        _part(body, Vector3(WALL, WALL_HEIGHT, outer.y), Vector3(side * (size.x + WALL) / 2, WALL_HEIGHT / 2, 0), tray_mat)
    sand = MeshInstance3D.new()
    sand.mesh = BoxMesh.new()
    sand.mesh.size = Vector3(size.x, 0.01, size.y)
    sand.mesh.material = _sand_mat
    sand.position = Vector3(0, SAND_TOP - 0.005, 0)
    _shell.add_child(sand)

func _part(body: StaticBody3D, box: Vector3, at: Vector3, mat: Material) -> void:
    var shape := CollisionShape3D.new()
    shape.shape = BoxShape3D.new()
    shape.shape.size = box
    shape.position = at
    body.add_child(shape)
    var mesh := MeshInstance3D.new()
    mesh.mesh = BoxMesh.new()
    mesh.mesh.size = box
    mesh.mesh.material = mat
    mesh.position = at
    body.add_child(mesh)
