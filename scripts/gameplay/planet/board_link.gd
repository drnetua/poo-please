extends Node3D
## One road or sea lane on the dispatch board (level-5-sheet.md). Drawn at setup as a
## strip between two places of the board ("Places/<from>", "Places/<to>"), shifted
## sideways by `bend` so two links between the same places sit side by side, with a
## switch at `switch_at` along it (apart on side-by-side links): a click lights or
## darkens the link. Dark, lit, or bright when
## the current route runs along it. Hidden (and unclickable) until the "routes" stat
## reaches `unlock`. PlanetRules reads it through data().

const WIDTH := 0.018
const COLORS := {&"dark": Color(0.35, 0.37, 0.4), &"lit": Color(0.95, 0.8, 0.3), &"route": Color(0.4, 1.0, 0.55)}

@export var id: StringName
@export var from: StringName
@export var to: StringName
@export_enum("road", "sea") var kind: String = "road"
@export var length := 10.0
@export var cost := 2.0
@export var cap := 1
@export var unlock := 0
@export var bend := 0.0
@export_range(0.1, 0.9) var switch_at := 0.5

var on_route := false
var _g: Node
var _switch: Node3D
var _grip: Area3D
var _mat := StandardMaterial3D.new()

func setup(gameplay: Node) -> void:
    _g = gameplay
    add_to_group("board_links")
    _build.call_deferred()   # setup runs inside propagate_call: no children may be added yet

func _build() -> void:
    var places: Node3D = get_parent().get_parent().get_node("Places")
    var a: Vector3 = places.get_node(String(from)).position
    var b: Vector3 = places.get_node(String(to)).position
    var side := (b - a).cross(Vector3.UP).normalized() * bend
    _mat.emission_enabled = true
    var strip := MeshInstance3D.new()
    var m := BoxMesh.new()
    m.size = Vector3(WIDTH * (1.0 if kind == "road" else 0.7), 0.004, a.distance_to(b))
    m.material = _mat
    strip.mesh = m
    strip.position = (a + b) / 2.0 + side + Vector3(0, 0.003, 0)
    strip.rotation.y = atan2(b.x - a.x, b.z - a.z)
    add_child(strip)
    _switch = Node3D.new()
    _switch.name = "Switch"
    _switch.position = a.lerp(b, switch_at) + side + Vector3(0, 0.011, 0)
    add_child(_switch)
    var knob := MeshInstance3D.new()
    var km := CylinderMesh.new()
    km.top_radius = 0.022
    km.bottom_radius = 0.026
    km.height = 0.012
    km.material = _mat
    knob.mesh = km
    _switch.add_child(knob)
    _grip = Area3D.new()
    var shape := CollisionShape3D.new()
    var box := BoxShape3D.new()
    box.size = Vector3(0.07, 0.04, 0.07)
    shape.shape = box
    _grip.add_child(shape)
    _switch.add_child(_grip)
    _refresh()

## The link as PlanetRules reads it.
func data() -> Dictionary:
    return {"id": id, "from": from, "to": to, "kind": StringName(kind), "length": length, "cost": cost, "cap": cap, "unlock": unlock}

func lit() -> bool:
    return _g.shift.links_on.get(id, false)

func on_press(_collider: Node, _point: Vector3) -> void:
    _g.shift.links_on[id] = not lit()
    Sound.play(&"press")
    _refresh()

func set_hover(on: bool, _collider: Node) -> void:
    Highlight.set_on(_switch, on)
    var board := get_tree().get_first_node_in_group("dispatch_board")
    if on:
        board.hovered = self
    elif board.hovered == self:
        board.hovered = null

func _process(_delta: float) -> void:
    if _grip != null:
        _refresh()

func _refresh() -> void:
    var shown := PlanetRules.unlocked(data(), _g.shift)
    visible = shown
    _grip.collision_layer = 1 if shown else 0
    var c: Color = COLORS[&"route" if on_route else (&"lit" if lit() else &"dark")]
    _mat.albedo_color = c
    _mat.emission = c * (0.8 if lit() else 0.0)
