extends GradeEnding
## CLEAR FLOOR in the room (cutscenes.md, cutscene 2, shots 1-5), staged on the key
## lines as they show:
## - MGMT_2_7_1  clamps rise around every object on the floor (hydraulics)
## - PATCH_2_9_2 clamps rise around the console and PATCH; he looks down at his tracks
## - MGMT_2_7_3  the classification: a low rumble
## - PATCH_2_9_3 everything lifts at once and swings toward the cargo hatch
## - MGMT_2_7_5  slow motion: the cat sails past the camera; fade to black (GradeEnding)
## Then the cutscene card takes over. Siblings "FloorClamps" and "ConsoleClamps"
## (clamp meshes, hidden and sunk until they rise).

const RISE := 0.35
const LIFTED := ["Belt", "Scanner", "Stopper", "Diverter", "Cleaner", "Patch", "Platform", "FloorClamps", "ConsoleClamps"]

func setup(gameplay: Node) -> void:
    super(gameplay)
    for c in ["FloorClamps", "ConsoleClamps"]:
        get_parent().get_node(c).visible = false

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
            cat_and_fade()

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
