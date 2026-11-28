extends Node3D
## SEAL, the class stamp and DISPATCH (room E, level-4-assembly.md). Click SEAL on a
## battery that passed the stand: it is sealed and stamped, and the M4.2 battery
## passport shows (DESTINATION: TOWER). Pull DISPATCH: the battery goes into the cargo
## hatch, tokens are paid (AssemblyRules.payout), the frame comes back empty. The first
## battery fires "first_battery" (PATCH 4.2). PATCH's automatic passports
## ("auto_passports") seal a passed battery by themselves; with "auto_dispatch" a
## sealed battery goes after AUTO_DELAY, and a pull by hand pays a speed bonus.
## Children: "Seal" and "Lever" (each with an Area3D), "Stamp" (dropped on SEAL).

const LEVER_ANGLE := 50.0
const AUTO_DELAY := 1.5

var busy := false
var _g: Node
var _auto_t := 0.0

func setup(gameplay: Node) -> void:
    _g = gameplay
    add_to_group("seal_station")
    add_to_group("machines")

func on_press(collider: Node, _point: Vector3) -> void:
    var part := collider.get_parent()
    if part.name == "Lever":
        dispatch(true)
    elif part.name == "Seal" and not seal():
        _lever_wobble(part)

## Seal and stamp a passed battery; the passport shows (false when refused).
func seal(auto: bool = false) -> bool:
    if _g.shift.stand != &"passed":
        return false
    _g.shift.stand = &"sealed"
    Sound.play(&"press")
    var tw := create_tween()
    tw.tween_property($Stamp, "position:y", $Stamp.position.y - 0.06, 0.08)
    tw.tween_property($Stamp, "position:y", $Stamp.position.y, 0.25)
    var text := tr("MGMT_4_2").format(AssemblyRules.passport(_g.shift.frame, _g.shift))
    if auto:
        _g.flow.say(text)   # PATCH's passports never cut off a beat
    else:
        _g.visor.show_message(text)
    return true

## Pull DISPATCH: false when refused (busy, or nothing sealed).
func dispatch(manual: bool = false) -> bool:
    if busy or _g.flow.locked or _g.shift.stand != &"sealed":
        _lever(8.0)
        return false
    busy = true
    Sound.play(&"lever")
    Sound.play(&"rumble")
    if _g.rig.current == GameEnums.Compass.E:
        _g.rig.shake(1.0)
    _lever(LEVER_ANGLE)
    get_tree().create_timer(GradeRules.value(_g.shift, &"dispatch_time", 1.5)).timeout.connect(_finish.bind(manual))
    return true

func _finish(manual: bool) -> void:
    var f: Array = _g.shift.frame
    var r := AssemblyRules.passport(f, _g.shift)
    r.payout = GradeRules.manual_payout(AssemblyRules.payout(f, _g.shift), manual, _g.shift)
    r.manual = manual
    r.containers = r.cells   # plans count cells shipped
    _g.shift.tokens += r.payout
    for i in f.size():
        f[i] = {}
    _g.shift.stand = &""
    _g.shift.dispatches += 1
    Sound.play(&"hatch")
    busy = false
    _g.flow.on_dispatch(r)
    _g.flow.event("first_battery")

func _process(delta: float) -> void:
    if _g == null or _g.flow.locked:
        return
    if _g.shift.stand == &"passed" and GradeRules.has(_g.shift, &"auto_passports"):
        seal(true)
    var ready: bool = _g.shift.stand == &"sealed" and not busy and GradeRules.has(_g.shift, &"auto_dispatch")
    _auto_t = _auto_t + delta if ready else 0.0
    if _auto_t >= AUTO_DELAY:
        _auto_t = 0.0
        dispatch(false)

func set_hover(on: bool, collider: Node) -> void:
    for n in [$Lever, $Seal]:
        Highlight.set_on(n, false)
    if on and collider != null:
        Highlight.set_on(collider.get_parent(), true)

func _lever(angle: float) -> void:
    var tw := create_tween()
    tw.tween_property($Lever, "rotation_degrees:z", angle, 0.15)
    tw.tween_property($Lever, "rotation_degrees:z", 0.0, 0.4)

func _lever_wobble(n: Node3D) -> void:
    var tw := create_tween()
    tw.tween_property(n, "rotation_degrees:y", 4.0, 0.05)
    tw.tween_property(n, "rotation_degrees:y", 0.0, 0.08)
