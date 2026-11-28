extends RigidBody3D
## A greybox piece in the tray: a small sphere carrying its PieceState. Its colour
## shows the litter on it (sandy = dirty, brown = clean); it glows under the pointer.
## Pressing it hands the press to the hand (bare hand lifts it; a scoop digs there).

const RADIUS := 0.035
const CLEAN := Color(0.36, 0.2, 0.09)
const DIRTY := Color(0.82, 0.72, 0.5)

var state: PieceState
var hand: Node   ## Set by the tray.
var _mat := StandardMaterial3D.new()

func _ready() -> void:
    mass = 0.05
    var shape := CollisionShape3D.new()
    shape.shape = SphereShape3D.new()
    shape.shape.radius = RADIUS
    add_child(shape)
    var mesh := MeshInstance3D.new()
    mesh.mesh = SphereMesh.new()
    mesh.mesh.radius = RADIUS
    mesh.mesh.height = RADIUS * 2.0
    mesh.material_override = _mat
    add_child(mesh)

func _process(_delta: float) -> void:
    if state != null:
        _mat.albedo_color = CLEAN.lerp(DIRTY, state.contamination)

func set_hover(on: bool, _collider: Node) -> void:
    Highlight.set_on(self, on and not freeze)

func on_press(_collider: Node, point: Vector3) -> void:
    if hand != null:
        hand.press(self, point)
