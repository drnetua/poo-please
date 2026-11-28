extends GradeEnding
## PERFECT BALANCE in the room (cutscenes.md, cutscene 4; level-4-assembly.md: the
## director is loaded as ballast), staged on the key lines as they show:
## - MGMT_4_7_1  every gauge in the Works swings to center; the rhythm resolves to one
##               even tone (the hum)
## - PATCH_4_9_2 "You are the only thing here that is not level." — the gauge under the
##               console swings off and will not settle
## - MGMT_4_7_3  the classification: rumble and shake
## - PATCH_4_9_3 "I can swim. Briefly." — the crane arm comes down and carries the
##               console out along the line of batteries, each behind the one in front
## - MGMT_4_7_5  LOADING: when the carry is done, the cat sails past; fade (GradeEnding)
## Siblings used: "Gauges" (children with a "Needle"), "BatteryFrame/Gauge/Needle",
## "ConsoleGauge/Needle", "Crane", "LineCell*" (the line the console is carried along).

const LEG := 1.4   ## Seconds per leg of the carry.
const LINE := ["LineCell0", "LineCell2", "LineCell4", "LineCell5"]

var _carrying := false
var _cat_waits := false
var _console_t := -1.0

func setup(gameplay: Node) -> void:
    super(gameplay)
    get_parent().get_node("Crane").visible = false

func on_line(id: StringName) -> void:
    match id:
        &"MGMT_4_7_1":
            _level_everything()
        &"PATCH_4_9_2":
            _console_t = 0.0
        &"MGMT_4_7_3":
            Sound.play(&"rumble")
            _g.rig.shake(1.5)
        &"PATCH_4_9_3":
            _carry()
        &"MGMT_4_7_5":
            if _carrying:
                _cat_waits = true
            else:
                cat_and_fade()

func _level_everything() -> void:
    Sound.hum(true, 1.0)
    var needles: Array = get_parent().get_node("Gauges").find_children("Needle", "", true, false)
    needles.append(get_parent().get_node("BatteryFrame/Gauge/Needle"))
    for n in needles:
        create_tween().tween_property(n, "rotation_degrees:z", 0.0, 1.2).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)

func _process(delta: float) -> void:
    if _console_t < 0.0:
        return
    _console_t += delta   # the one gauge that will not settle
    get_parent().get_node("ConsoleGauge/Needle").rotation_degrees.z = -55.0 + sin(_console_t * 7.0) * 12.0

func _carry() -> void:
    _carrying = true
    var crane: Node3D = get_parent().get_node("Crane")
    var cam: Camera3D = _g.camera()
    crane.visible = true
    crane.global_position = cam.global_position + Vector3(0, 0.9, 0)
    Sound.play(&"hydraulic")
    await create_tween().tween_property(crane, "global_position", cam.global_position + Vector3(0, 0.25, 0), 1.0).finished
    crane.reparent(_g.rig)   # the arm holds the console from here on
    await create_tween().tween_property(_g.rig, "global_position:y", _g.rig.global_position.y + 0.5, LEG).finished
    for name in LINE:
        var at: Node3D = get_parent().get_node(name)
        var to: Vector3 = _g.rig.global_position + (at.global_position + Vector3(0, 0.55, 0.6)) - cam.global_position
        Sound.play(&"whoosh")
        await create_tween().tween_property(_g.rig, "global_position", to, LEG).set_trans(Tween.TRANS_SINE).finished
    Sound.hum(false)
    _carrying = false
    if _cat_waits:
        cat_and_fade()

func _exit_tree() -> void:
    Sound.hum(false)   # the even tone never follows into the cutscene
