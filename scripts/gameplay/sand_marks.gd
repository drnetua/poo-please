extends Node3D
## Marks in the sand (room-feel.md), child of the Tray: a finger groove drawn while
## the bare hand holds on the sand, the ~1.3 cm furrow a scoop dig leaves, and the
## small spill of sand once the scoop is level. Capped; the oldest mark goes first.
## Cleared when the filler is replaced.

const MAX_MARKS := 200
const GROOVE_STEP := 0.006   ## Metres between groove dots.
const GROOVE_RADIUS := 0.007
const FURROW_RADIUS := 0.013
const FURROW_STRETCH := 2.5
const COLOR := Color(0.45, 0.38, 0.28, 0.55)

var _marks: Array[MeshInstance3D] = []
var _last = null   ## Last groove point (Vector3) or null.
var _mat: StandardMaterial3D

func _ready() -> void:
    _mat = StandardMaterial3D.new()
    _mat.albedo_color = COLOR
    _mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    _mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

func count() -> int:
    return _marks.size()

## Continue a groove to this world point (a new dot every GROOVE_STEP).
func groove_to(point: Vector3) -> void:
    if _last == null or (point - _last).length() >= GROOVE_STEP:
        _mark(point, GROOVE_RADIUS, 1.0)
        _last = point

func end_groove() -> void:
    _last = null

func furrow(point: Vector3) -> void:
    _mark(point, FURROW_RADIUS, FURROW_STRETCH)

func spill(point: Vector3) -> void:
    var p := CPUParticles3D.new()
    p.one_shot = true
    p.amount = 14
    p.lifetime = 0.6
    p.explosiveness = 0.9
    p.direction = Vector3.UP
    p.spread = 60.0
    p.initial_velocity_min = 0.2
    p.initial_velocity_max = 0.5
    p.gravity = Vector3(0, -3.0, 0)
    p.scale_amount_min = 0.004
    p.scale_amount_max = 0.008
    var m := SphereMesh.new()
    m.radius = 1.0
    m.height = 2.0
    p.mesh = m
    p.color = get_parent().sand.mesh.material.albedo_color
    add_child(p)
    p.global_position = point
    p.emitting = true
    get_tree().create_timer(1.5).timeout.connect(p.queue_free)

func clear() -> void:
    for m in _marks:
        m.queue_free()
    _marks.clear()
    _last = null

func _mark(point: Vector3, radius: float, stretch: float) -> void:
    var m := MeshInstance3D.new()
    var disc := CylinderMesh.new()
    disc.top_radius = radius
    disc.bottom_radius = radius
    disc.height = 0.002
    disc.material = _mat
    m.mesh = disc
    m.scale = Vector3(1.0, 1.0, stretch)
    add_child(m)
    var local: Vector3 = get_parent().to_local(point)
    m.position = Vector3(local.x, get_parent().SAND_TOP + 0.001, local.z)
    _marks.append(m)
    if _marks.size() > MAX_MARKS:
        _marks.pop_front().queue_free()
