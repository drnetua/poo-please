extends Node3D
## The player's hand at N (child of the Tray). Bare hand: press and hold a piece to
## lift it. With a scoop (GradeRules.scoop_capacity > 0) a press on the tray digs
## (child "Scoop") and carries up to that many pieces. While carrying, shaking the
## mouse cleans every piece (Cleaning; one shaken too hard breaks and falls back).
## Release over the box to put the load in (a scoop pours it); elsewhere it falls back.
## In group "machines": turning is refused while something is held.

const HOLD_HEIGHT := 0.22   ## Above the tray floor, metres.
const SHAKE_SMOOTH := 10.0  ## Per second; evens out per-frame mouse spikes (~0.1 s).
const SPREAD := 0.03        ## Spacing of pieces carried on the scoop.
const RUSTLE_SPEED := 3.0   ## Shaking faster than this rustles the litter...
const RUSTLE_EVERY := 0.45  ## ...at most this often (seconds).

var busy: bool:
    get:
        return not _held.is_empty() or $Scoop.digging()

var _g: Node
var _held: Array[RigidBody3D] = []
var _strain := {}    ## piece -> running over-speed time.
var _motion := 0.0   ## Mouse travel this frame, pixels.
var _speed := 0.0    ## Smoothed shake speed, screen heights per second.
var _grooving := false   ## Bare hand held on the sand: drawing a groove.
var _rustle_t := 0.0

func setup(gameplay: Node) -> void:
    _g = gameplay
    add_to_group("machines")

func holding() -> Array[RigidBody3D]:
    return _held

func scooping() -> bool:
    return GradeRules.scoop_capacity(_g.shift) > 0

## A press on a piece (or on the tray, piece = null) at a world point.
func press(piece: RigidBody3D, point: Vector3) -> void:
    if busy or _g.is_busy():
        return
    if scooping():
        Sound.play(&"rustle")
        $Scoop.dig(point, _capture)
    elif piece != null:
        _take([piece])
    else:
        _grooving = true   # finger in the sand (room-feel.md)
        _marks().groove_to(point)

## Bare-hand pick-up of one piece.
func grab(piece: RigidBody3D) -> void:
    press(piece, piece.global_position)

func _marks() -> Node:
    return get_parent().get_node("SandMarks")

func _capture(point: Vector3) -> void:
    _marks().furrow(point)
    var pieces: Array = get_parent().pieces()
    var picked := ScoopPick.pick(pieces.map(func(p: Node3D) -> Vector3: return p.global_position),
        point, $Scoop.radius(), GradeRules.scoop_capacity(_g.shift))
    _take(picked.map(func(i: int) -> RigidBody3D: return pieces[i]))

func _take(pieces: Array) -> void:
    for p: RigidBody3D in pieces:
        p.freeze = true
        _held.append(p)
        _strain[p] = 0.0
    _speed = 0.0

func _input(event: InputEvent) -> void:
    if event is InputEventMouseMotion:
        _motion += event.relative.length()
    elif event.is_action_released("interact"):
        if _grooving:
            _grooving = false
            _marks().end_groove()
        if not _held.is_empty():
            release(event.position)
        elif $Scoop.digging():
            $Scoop.abort()   # let go before the load was captured

func _process(delta: float) -> void:
    if _g == null:
        return
    var raw := _motion / get_viewport().get_visible_rect().size.y / maxf(delta, 0.001)
    _motion = 0.0
    _rustle_t -= delta
    if _grooving:
        var at = _g.ray_plane(_g.pointer.pos, get_parent().global_position.y + get_parent().SAND_TOP)
        if at != null and _on_sand(at):
            _marks().groove_to(at)
    if _held.is_empty():
        _g.visor.show_readings("")
        return
    _place()
    _speed = lerpf(_speed, raw, clampf(delta * SHAKE_SMOOTH, 0.0, 1.0))
    var rate := GradeRules.clean_rate(_g.shift)
    var limit := GradeRules.break_speed(_g.shift)
    for p in _held.duplicate():
        _strain[p] = Cleaning.step(p.state, _speed, delta, rate, _strain[p], limit)
        if _strain[p] < 0.0:   # shaken too hard: it broke and falls back dirty
            _held.erase(p)
            Sound.play(&"crack")
            get_parent().drop(p)
    if _speed > RUSTLE_SPEED and _rustle_t <= 0.0:
        _rustle_t = RUSTLE_EVERY
        Sound.play(&"rustle")
    _show_readings()

## Let go at a screen point: into the box if over it, else back into the tray.
func release(screen_pos: Vector2) -> void:
    var load: Array[RigidBody3D] = _held.duplicate()
    var hit: Dictionary = _g.pick(screen_pos, load.map(func(p: RigidBody3D) -> RID: return p.get_rid()))
    var box: Node = get_tree().get_first_node_in_group("collection_box")
    var over_box: bool = box != null and hit.get("collider") != null and box.is_ancestor_of(hit.collider)
    _held.clear()
    if scooping():
        $Scoop.pour(func() -> void: _deliver(load, over_box, box))
    else:
        _deliver(load, over_box, box)

func _deliver(load: Array[RigidBody3D], over_box: bool, box: Node) -> void:
    for p in load:
        if not is_instance_valid(p):
            continue
        if over_box:
            box.accept(p)
        else:
            get_parent().drop(p)

## Keep held pieces under the pointer (bare hand) or on the scoop head.
func _place() -> void:
    if scooping():
        var head: Vector3 = $Scoop.global_position
        for i in _held.size():
            _held[i].global_position = head + Vector3((i % 3 - 1) * SPREAD, 0.03, (i / 3) * SPREAD)
        return
    var at = _g.ray_plane(_g.pointer.pos, get_parent().global_position.y + HOLD_HEIGHT)
    if at != null:
        _held[0].global_position = at

func _on_sand(at: Vector3) -> bool:
    var local: Vector3 = get_parent().to_local(at)
    var half: Vector2 = get_parent().size / 2.0
    return absf(local.x) <= half.x and absf(local.z) <= half.y

func _show_readings() -> void:
    if not _g.shift.visor_on:
        return
    var q := 0.0
    var c := 0.0
    for p in _held:
        q += p.state.quality
        c += p.state.contamination
    _g.visor.show_readings(tr("UI_READINGS").format({
        "quality": roundi(q / _held.size() * 100.0), "clean": roundi((1.0 - c / _held.size()) * 100.0)}))
