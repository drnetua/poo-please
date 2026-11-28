extends Node3D
## CLEAR FLOOR in the room (cutscenes.md, cutscene 2, shots 1-5), staged on the key
## lines as they show (GradeFlow wires Dialogue.line here):
## - MGMT_2_7_1  clamps rise around every object on the floor (hydraulics)
## - PATCH_2_9_2 clamps rise around the console and PATCH; he looks down at his tracks
## - MGMT_2_7_3  the classification: a low rumble
## - PATCH_2_9_3 everything lifts at once and swings toward the cargo hatch
## - MGMT_2_7_5  slow motion: the cat sails past the camera; fade to black
## Then the cutscene card takes over. Siblings "FloorClamps" and "ConsoleClamps"
## (clamp meshes, hidden and sunk until they rise); child "Cat" (the flying tabby).

signal done

const RISE := 0.35
const LIFTED := ["Belt", "Scanner", "Stopper", "Diverter", "Cleaner", "Patch", "Platform", "FloorClamps", "ConsoleClamps"]

var _g: Node
var _finale := false
var _over := false

func setup(gameplay: Node) -> void:
    _g = gameplay
    add_to_group("grade_ending")
    $Cat.visible = false
    for c in ["FloorClamps", "ConsoleClamps"]:
        get_parent().get_node(c).visible = false

func begin() -> void:
    if _g.rig.current != GameEnums.Compass.N:
        _g.rig.turn(GameEnums.Compass.N)   # the camera turns back to the floor by itself

func on_line(id: StringName) -> void:
    match id:
        &"MGMT_2_7_1":
            _rise(get_parent().get_node("FloorClamps"))
        &"PATCH_2_9_2":
            _rise(get_parent().get_node("ConsoleClamps"))
            var body: Node3D = get_parent().get_node("Patch/Body")
            create_tween().tween_property(body, "rotation_degrees:x", 25.0, 0.8)
        &"MGMT_2_7_3":
            Sound.play(&"rumble")
            _g.rig.shake(1.5)
        &"PATCH_2_9_3":
            _lift()
        &"MGMT_2_7_5":
            _cat_and_fade()

## Await the end of the staging (runs the finale now if the lines went by quickly).
func finish() -> void:
    if not _finale:
        _cat_and_fade()
    if not _over:
        await done

func _rise(clamps: Node3D) -> void:
    clamps.visible = true
    Sound.play(&"hydraulic")
    create_tween().tween_property(clamps, "position:y", clamps.position.y + RISE, 1.2).set_trans(Tween.TRANS_SINE)

func _lift() -> void:
    Sound.play(&"hydraulic")
    Sound.play(&"rumble")
    var tw := create_tween().set_parallel()
    for name in LIFTED:
        var n := get_parent().get_node_or_null(name) as Node3D
        if n != null:
            tw.tween_property(n, "position", n.position + Vector3(0.6, 0.6, 0.3), 3.0).set_trans(Tween.TRANS_SINE)
    tw.tween_property(_g.rig, "position:y", _g.rig.position.y + 0.25, 3.0).set_trans(Tween.TRANS_SINE)

func _cat_and_fade() -> void:
    _finale = true
    var cam: Camera3D = _g.camera()
    var cat: Node3D = $Cat
    cat.visible = true
    for n in ["Patch/Body/Cat", "Patch/Body/CatHead"]:   # she leaves his casing
        get_parent().get_node(n).visible = false
    cat.global_position = cam.global_position + cam.global_basis * Vector3(-0.55, 0.1, -0.45)
    Sound.play(&"meow_slow")
    var tw := create_tween().set_parallel()
    tw.tween_property(cat, "global_position", cam.global_position + cam.global_basis * Vector3(0.55, -0.05, -0.4), 2.6)
    tw.tween_property(cat, "rotation_degrees:z", 200.0, 2.6)
    await tw.finished
    var fade := ColorRect.new()
    fade.color = Color(0, 0, 0, 0)
    fade.set_anchors_preset(Control.PRESET_FULL_RECT)
    var layer := CanvasLayer.new()
    layer.layer = 50
    layer.add_child(fade)
    add_child(layer)
    await create_tween().tween_property(fade, "color:a", 1.0, 1.0).finished
    _over = true
    done.emit()
