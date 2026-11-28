extends Node3D
## Renders whatever grade sits in Game.shift. One scene for all five grades:
## instances the shared camera rig + visor, then the grade's blockout (greybox fallback).

const ROOM_RIG := preload("res://scenes/systems/RoomRig.tscn")
const VISOR := preload("res://ui/hud/Visor.tscn")

var rig: Node3D
var visor: CanvasLayer

func _ready() -> void:
    rig = ROOM_RIG.instantiate()
    add_child(rig)
    visor = VISOR.instantiate()
    add_child(visor)
    if Game.shift == null or Game.shift.def == null:
        push_warning("Gameplay opened with no active shift.")
        _build_greybox()
        return
    var def := Game.shift.def
    if def.blockout_scene != null:
        add_child(def.blockout_scene.instantiate())
    else:
        _build_greybox()
    visor.set_hud_visible(Game.shift.visor_on)
    visor.show_balance(Game.shift.tokens)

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
