extends Node3D
## One container on the Hall belt (level-2-hall.md): a batch with volume, quality
## (fixed) and contamination, carried in its PieceState. Greybox: a box tinted by its
## contamination. Press and hold it at the stopper to scan it; click it while it is
## jammed to work the jam loose by hand.

const SIZE := 0.11
const CLEAN := Color(0.55, 0.6, 0.65)
const DIRTY := Color(0.55, 0.45, 0.25)

var state: PieceState
var scanned := false
var exact := false            ## A manual scan (or PATCH's rescan) reads the true values.
var reading := Vector2.ZERO   ## What the scan read: x = quality, y = contamination.
var _mat := StandardMaterial3D.new()

func _ready() -> void:
    var mesh := MeshInstance3D.new()
    mesh.mesh = BoxMesh.new()
    mesh.mesh.size = Vector3(SIZE, SIZE * 0.8, SIZE)
    mesh.material_override = _mat
    add_child(mesh)
    var area := Area3D.new()
    var shape := CollisionShape3D.new()
    shape.shape = BoxShape3D.new()
    shape.shape.size = Vector3(SIZE, SIZE, SIZE) * 1.2
    area.add_child(shape)
    add_child(area)

func _process(_delta: float) -> void:
    if state != null:
        _mat.albedo_color = CLEAN.lerp(DIRTY, state.contamination)

## Record a scan: exact (by hand) or the automatic scanner's noisy reading.
func read(value: Vector2, is_exact: bool) -> void:
    reading = value
    exact = is_exact
    scanned = true

func on_press(_collider: Node, _point: Vector3) -> void:
    var belt := get_tree().get_first_node_in_group("belt")
    if belt != null and belt.jammed and not belt.units.is_empty() and belt.units[0] == self:
        belt.clear_by_hand()
        return
    var scanner := get_tree().get_first_node_in_group("scanner")
    if scanner != null:
        scanner.hold(self)

func set_hover(on: bool, _collider: Node) -> void:
    Highlight.set_on(self, on)
