extends GradeEnding
## OPEN INTAKE in the room (cutscenes.md, cutscene 3; level-3-plant.md: the player,
## with the console, rides through their own line from the inside), staged on the key
## lines as they show:
## - MGMT_3_6_1  the hopper opens wide and glows (hydraulics)
## - MGMT_3_6_2  the query: the console creeps toward the intake
## - PATCH_3_8_2 "I would step back." — he does
## - MGMT_3_6_3  the classification: rumble and shake
## - PATCH_3_8_3 the ride: into the hopper, past the reactor window, through the
##               stabilizer and the press
## - MGMT_3_6_5  ACCEPTING: when the ride is done, the cat sails past; fade (GradeEnding)
## Siblings used: "Hopper" (walls "C"/"D" fold out, "IntakeGlow" light), "Patch",
## "Reactor", "CellLine/Stabilizer", "CellLine/Press".

const STEP := 1.6   ## Seconds per leg of the ride.
## Each stop: the sibling to pass, where the camera sits from it, the rig's turn (deg).
const RIDE := [["Hopper", Vector3(0.0, 0.3, 0.3), 0.0], ["Reactor", Vector3(0.0, 0.45, 0.6), 0.0],
    ["CellLine/Stabilizer", Vector3(-0.42, 0.22, 0.0), -90.0], ["CellLine/Press", Vector3(-0.38, 0.2, 0.0), -90.0]]

var _riding := false
var _cat_waits := false

func setup(gameplay: Node) -> void:
    super(gameplay)
    get_parent().get_node("Hopper/IntakeGlow").visible = false

func on_line(id: StringName) -> void:
    match id:
        &"MGMT_3_6_1":
            _open_intake()
        &"MGMT_3_6_2":
            Sound.play(&"rumble")
            create_tween().tween_property(_g.rig, "position:z", _g.rig.position.z - 0.12, 1.5).set_trans(Tween.TRANS_SINE)
        &"PATCH_3_8_2":
            var patch: Node3D = get_parent().get_node("Patch")
            Sound.play(&"tracks")
            create_tween().tween_property(patch, "position:x", patch.position.x + 0.3, 1.2)
        &"MGMT_3_6_3":
            Sound.play(&"rumble")
            _g.rig.shake(1.5)
        &"PATCH_3_8_3":
            _ride()
        &"MGMT_3_6_5":
            if _riding:
                _cat_waits = true
            else:
                cat_and_fade()

func _open_intake() -> void:
    var hopper: Node3D = get_parent().get_node("Hopper")
    hopper.get_node("IntakeGlow").visible = true
    Sound.play(&"hydraulic")
    var tw := create_tween().set_parallel()
    tw.tween_property(hopper.get_node("C"), "rotation_degrees:z", 70.0, 1.2)
    tw.tween_property(hopper.get_node("D"), "rotation_degrees:z", -70.0, 1.2)

func _ride() -> void:
    _riding = true
    Sound.play(&"hydraulic")
    var cam: Camera3D = _g.camera()
    for stop in RIDE:
        var at: Node3D = get_parent().get_node(stop[0])
        await create_tween().tween_property(_g.rig, "rotation_degrees:y", stop[2], 0.4).finished
        var to: Vector3 = _g.rig.global_position + (at.global_position + stop[1]) - cam.global_position
        Sound.play(&"whoosh")
        await create_tween().tween_property(_g.rig, "global_position", to, STEP).set_trans(Tween.TRANS_SINE).finished
    _riding = false
    if _cat_waits:
        cat_and_fade()
