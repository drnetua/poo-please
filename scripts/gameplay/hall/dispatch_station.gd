extends Node3D
## Dispatch (room E): the Premium and Standard crates fill from their lanes. Click a
## crate to seal it — the M2.2 manifest shows on the visor — then pull the DISPATCH
## lever: sealed crates go into the cargo hatch, tokens are paid (HallRules), and an
## empty crate takes their place. Part-full crates go at a penalty. With "auto_seal"
## full crates seal themselves; with "auto_dispatch" sealed crates go out by themselves
## after AUTO_DELAY — pulling the lever by hand still pays a speed bonus. Crates grow
## with their capacity.
## Children: "Crate_premium", "Crate_standard" (Node3D with Area3D), "Lever" (Node3D
## with Area3D), "Lid_premium"/"Lid_standard" (meshes).

const LEVER_ANGLE := 50.0
const CUBE := 0.045
const AUTO_DELAY := 2.0

var busy := false
var _g: Node
var _cubes := {}   ## lane -> Array of fill cube meshes
var _auto_t := 0.0

func setup(gameplay: Node) -> void:
    _g = gameplay
    add_to_group("dispatch_station")
    add_to_group("machines")
    for lane in HallRules.CRATE_LANES:
        if not _g.shift.crates.has(lane):
            var empty: Array[PieceState] = []
            _g.shift.crates[lane] = empty
        _cubes[lane] = []

func can_take(lane: StringName) -> bool:
    return not _g.shift.sealed.has(lane) and _g.shift.crates[lane].size() < HallRules.crate_capacity(_g.shift)

func add(lane: StringName, piece: PieceState) -> void:
    _g.shift.crates[lane].append(piece)

func on_press(collider: Node, _point: Vector3) -> void:
    var part := collider.get_parent()
    if part.name == "Lever":
        dispatch(true)
    elif String(part.name).begins_with("Crate_"):
        seal(StringName(String(part.name).trim_prefix("Crate_")))

## Seal a non-empty crate and show its manifest.
func seal(lane: StringName) -> bool:
    if _g.shift.sealed.has(lane) or _g.shift.crates[lane].is_empty():
        return false
    _g.shift.sealed[lane] = true
    Sound.play(&"hatch")
    _g.visor.show_message(tr("MGMT_2_2").format({"crates": 1,
        "grade": tr("UI_LANE_" + String(lane).to_upper()),
        "hands": int(GradeRules.value(_g.shift, &"habitats", 1.0))}))
    return true

## Pull DISPATCH (manual) or let auto-dispatch send: false when refused (busy, or
## nothing sealed).
func dispatch(manual: bool = false) -> bool:
    if busy or _g.flow.locked or _g.shift.sealed.is_empty():
        _wobble()
        return false
    busy = true
    Sound.play(&"lever")
    Sound.play(&"rumble")
    if _g.rig.current == GameEnums.Compass.E:
        _g.rig.shake(1.0)
    var tw := create_tween()
    tw.tween_property($Lever, "rotation_degrees:z", LEVER_ANGLE, 0.15)
    tw.tween_property($Lever, "rotation_degrees:z", 0.0, 0.4)
    get_tree().create_timer(GradeRules.value(_g.shift, &"dispatch_time", 1.5)).timeout.connect(_finish.bind(manual))
    return true

func _finish(manual: bool) -> void:
    for lane in _g.shift.sealed.keys():
        var r := HallRules.crate_report(_g.shift.crates[lane], lane, _g.shift)
        r.manual = manual
        r.payout = HallRules.dispatch_payout(r.payout, manual, _g.shift)
        _g.shift.tokens += r.payout
        get_tree().call_group("hall_monitor", "on_crate", r)
        var empty: Array[PieceState] = []
        _g.shift.crates[lane] = empty
        _g.shift.sealed.erase(lane)
        _g.shift.dispatches += 1
        _g.flow.on_dispatch(r)
    Sound.play(&"hatch")
    busy = false

func set_hover(on: bool, collider: Node) -> void:
    for n in [$Lever, $Crate_premium, $Crate_standard]:
        Highlight.set_on(n, false)
    if on and collider != null:
        Highlight.set_on(collider.get_parent(), true)   # the lever or the crate

func _process(delta: float) -> void:
    if _g == null:
        return
    var cap := HallRules.crate_capacity(_g.shift)
    for lane in HallRules.CRATE_LANES:
        get_node("Lid_" + String(lane)).visible = _g.shift.sealed.has(lane)
        get_node("Crate_" + String(lane)).scale = Vector3.ONE * clampf(pow(cap / 6.0, 0.25), 1.0, 1.4)
        _fill(lane, _g.shift.crates[lane].size())
        if GradeRules.has(_g.shift, &"auto_seal") and _g.shift.crates[lane].size() >= cap:
            seal(lane)
    _auto_t = _auto_t + delta if not _g.shift.sealed.is_empty() else 0.0
    if GradeRules.has(_g.shift, &"auto_dispatch") and _auto_t >= AUTO_DELAY and not busy and not _g.flow.locked:
        _auto_t = 0.0
        dispatch(false)

func _fill(lane: StringName, n: int) -> void:
    var cubes: Array = _cubes[lane]
    var crate: Node3D = get_node("Crate_" + String(lane))
    while cubes.size() < n:
        var c := MeshInstance3D.new()
        c.mesh = BoxMesh.new()
        c.mesh.size = Vector3.ONE * CUBE
        var i := cubes.size()
        c.position = Vector3((i % 3 - 1) * CUBE * 1.2, CUBE * (0.6 + floorf(i / 6.0)), (float(i / 3 % 2) - 0.5) * CUBE * 1.2)
        crate.add_child(c)
        cubes.append(c)
    while cubes.size() > n:
        cubes.pop_back().queue_free()

func _wobble() -> void:
    var tw := create_tween()
    tw.tween_property($Lever, "rotation_degrees:z", 8.0, 0.06)
    tw.tween_property($Lever, "rotation_degrees:z", 0.0, 0.1)
