extends Node3D
## The dispatch board in N (level-5-sheet.md): a lit map of places ("Places/<id>": the
## Works, the ports, the citadel) and links ("Links/*", board_link.gd). Batteries from
## the Assembly Works arrive at `inflow` per minute up to `works_storage` (the flow
## waits, nothing is lost) and show as a count at the Works. The current route
## (PlanetRules.route, the fastest chain of lit links) is drawn bright; every shipment
## under way is a cargo marker moving along its links (it stands still while a
## disruption stops it); closed links show red. Visor: the route, LINKS BUSY
## (a lit route whose links are full), ROUTE CLOSED (a disruption) or NO ROUTE,
## the waiting count, and with route hints the hovered link's time and cost.

const MARKER_COLOR := Color(1.0, 0.55, 0.2)

var route: Array = []
var hovered: Node
var dimmed := false
var _g: Node
var _due := 0.0
var _links := {}
var _markers: Array[MeshInstance3D] = []

func setup(gameplay: Node) -> void:
    _g = gameplay
    add_to_group("dispatch_board")
    add_to_group("status_lines")
    for l in $Links.get_children():
        _links[l.id] = l
    Clock.tick.connect(_on_tick)

func links() -> Array:
    return _links.values().map(func(l: Node) -> Dictionary: return l.data())

func status_lines() -> Array[String]:
    var s: GradeState = _g.shift
    var out: Array[String] = [tr("UI_WAITING").format({"n": s.waiting, "cap": int(GradeRules.value(s, &"works_storage", 24.0))})]
    if route.is_empty():
        var lit := PlanetRules.route(links(), s, false)
        var shut := PlanetNetwork.closed_links(links(), s)
        out.append(tr("UI_NO_ROUTE" if lit.is_empty() else ("UI_ROUTE_CLOSED" if lit.any(func(l: Dictionary) -> bool: return shut.has(l.id)) else "UI_ROUTE_BUSY")))
    else:
        out.append(tr("UI_ROUTE").format({"route": route_names(route), "time": roundi(PlanetRules.route_time(route, s)),
            "cost": roundi(PlanetRules.route_cost(route))}))
    if hovered != null and GradeRules.has(s, &"route_hints"):
        var d: Dictionary = hovered.data()
        out.append(tr("UI_LINK_HINT").format({"link": tr("UI_LINK_" + String(d.kind).to_upper()),
            "time": roundi(PlanetRules.leg_time(d, s)), "cost": roundi(d.cost)}))
    return out

## "WORKS → PORT SOUTH → CITADEL".
func route_names(r: Array) -> String:
    var names := [tr("UI_PLACE_" + String(r[0].from).to_upper())]
    for l in r:
        names.append(tr("UI_PLACE_" + String(l.to).to_upper()))
    return " → ".join(names)

func _on_tick(delta: float) -> void:
    if _g.flow.locked:
        return
    _due += delta * GradeRules.inflow(_g.shift) / 60.0
    while _due >= 1.0:
        _due -= 1.0
        _g.shift.waiting = mini(_g.shift.waiting + 1, int(GradeRules.value(_g.shift, &"works_storage", 24.0)))

func _process(_delta: float) -> void:
    if _g == null:
        return
    route = PlanetRules.route(links(), _g.shift)
    var on := route.map(func(l: Dictionary) -> StringName: return l.id)
    var shut := PlanetNetwork.closed_links(links(), _g.shift)
    for id in _links:
        _links[id].on_route = id in on
        _links[id].closed = shut.has(id)
    $Places/works/Count.text = str(_g.shift.waiting)
    _draw_markers()

func _draw_markers() -> void:
    var live: Array = _g.shift.shipments.filter(func(sh: Dictionary) -> bool: return PlanetRules.phase(sh) != &"arrived")
    while _markers.size() < live.size():
        _markers.append(_new_marker())
    for i in _markers.size():
        _markers[i].visible = i < live.size()
        if i < live.size():
            _markers[i].position = _where(live[i]) + Vector3(0, 0.02, 0)

## Where a shipment is on the board: along its roads, at the port, along its lanes.
func _where(sh: Dictionary) -> Vector3:
    match PlanetRules.phase(sh):
        &"road":
            return _along(sh.roads, sh.t / sh.road)
        &"port":
            return _along(sh.roads, 1.0)
        _:
            return _along(sh.seas, (sh.t - sh.road - sh.port) / sh.sea)

func _along(ids: Array, f: float) -> Vector3:
    var pts: Array[Vector3] = []
    for id in ids:
        var way: Array[Vector3] = _links[id].points()
        if not pts.is_empty():
            way.pop_front()
        pts.append_array(way)
    var total := 0.0
    for i in pts.size() - 1:
        total += pts[i].distance_to(pts[i + 1])
    var left := clampf(f, 0.0, 1.0) * total
    for i in pts.size() - 1:
        var seg := pts[i].distance_to(pts[i + 1])
        if left <= seg or i == pts.size() - 2:
            return pts[i].lerp(pts[i + 1], clampf(left / maxf(seg, 0.001), 0.0, 1.0))
        left -= seg
    return pts[0] if not pts.is_empty() else Vector3.ZERO

func _new_marker() -> MeshInstance3D:
    var m := MeshInstance3D.new()
    var s := SphereMesh.new()
    s.radius = 0.02
    s.height = 0.04
    var mat := StandardMaterial3D.new()
    mat.albedo_color = MARKER_COLOR
    mat.emission_enabled = true
    mat.emission = MARKER_COLOR
    s.material = mat
    m.mesh = s
    $Markers.add_child(m)
    return m

## The confession: the board dims by itself, every link going dark (and lights
## again after).
func dim(on: bool) -> void:
    dimmed = on
    var mat: StandardMaterial3D = $Sea.mesh.material
    create_tween().tween_property(mat, "emission_energy_multiplier", 0.05 if on else 0.4, 1.5)
