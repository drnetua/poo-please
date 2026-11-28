extends Node3D
## Renders whatever grade sits in Game.shift. One scene for all five grades:
## instances the shared camera rig + visor, the grade's blockout (greybox fallback),
## the flow director and the pointer, then hands itself to every node's setup().

const ROOM_RIG := preload("res://scenes/systems/RoomRig.tscn")
const VISOR := preload("res://ui/hud/Visor.tscn")
const FLOW := preload("res://scripts/gameplay/grade_flow.gd")
const POINTER := preload("res://scripts/gameplay/pointer.gd")

var rig: Node3D
var visor: CanvasLayer
var shift: GradeState
var shop: Shop
var flow: Node
var pointer: Node

func _ready() -> void:
    rig = ROOM_RIG.instantiate()
    add_child(rig)
    visor = VISOR.instantiate()
    add_child(visor)
    shift = Game.shift
    if shift == null or shift.def == null:
        push_warning("Gameplay opened with no active shift.")
        _build_greybox()
        return
    shop = Shop.new(shift.def, shift)
    if shift.def.blockout_scene != null:
        add_child(shift.def.blockout_scene.instantiate())
    else:
        _build_greybox()
    flow = FLOW.new()
    add_child(flow)
    pointer = POINTER.new()
    add_child(pointer)
    visor.set_hud_visible(shift.visor_on)
    propagate_call("setup", [self])

func camera() -> Camera3D:
    return rig.get_node("Camera")

## True while the camera turns, a machine works or the flow has taken control.
func is_busy() -> bool:
    if rig.busy or (flow != null and flow.locked):
        return true
    return get_tree().get_nodes_in_group("machines").any(func(m: Node) -> bool: return m.busy)

## Ray from the camera through a screen point; {} when nothing is hit.
func pick(screen_pos: Vector2, exclude: Array = []) -> Dictionary:
    var cam := camera()
    var from := cam.project_ray_origin(screen_pos)
    var q := PhysicsRayQueryParameters3D.create(from, from + cam.project_ray_normal(screen_pos) * 20.0)
    q.collide_with_areas = true
    var ex: Array[RID] = []
    ex.assign(exclude)
    q.exclude = ex
    return get_world_3d().direct_space_state.intersect_ray(q)

## Where the ray through a screen point meets the horizontal plane at height y (or null).
func ray_plane(screen_pos: Vector2, y: float) -> Variant:
    var cam := camera()
    return Plane(Vector3.UP, y).intersects_ray(cam.project_ray_origin(screen_pos), cam.project_ray_normal(screen_pos))

## Three grey boxes (W/N/E) + a light, so a grade with no blockout still shows something.
func _build_greybox() -> void:
    var light := DirectionalLight3D.new()
    light.rotation_degrees = Vector3(-50, -30, 0)
    add_child(light)
    var spots := {
        GameEnums.Compass.W: Vector3(-2, 0, 0),
        GameEnums.Compass.N: Vector3(0, 0, -2),
        GameEnums.Compass.E: Vector3(2, 0, 0),
    }
    for side in spots:
        var box := MeshInstance3D.new()
        box.mesh = BoxMesh.new()
        box.position = spots[side]
        add_child(box)
