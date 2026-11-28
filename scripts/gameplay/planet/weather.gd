extends Node3D
## Disruptions on the board (level-5-planet.md: a storm, road repairs, a congested
## port; cargo does not vanish, it waits). Child of the Board, so it draws in board
## coordinates: a dark cloud over the closed lane, road or port; a pale, blinking one
## while only forecast. Rolls new ones (PlanetNetwork.roll), runs them down, and adds
## visor lines: the forecast (PATCH's, or his honest one after the confession), what
## is closed, and the transport summary while it is on.
## After the PATCH (alone) observation step, the next disruption is a storm on the
## south lane, and its warning plays PATCH 5.7 ("honest_forecast" beat).

const CLOUD := Color(0.25, 0.27, 0.32)
const FORECAST := Color(0.85, 0.88, 0.95, 0.5)

var _g: Node
var _board: Node3D
var _rng := RandomNumberGenerator.new()
var _clouds: Array[MeshInstance3D] = []
var _t := 0.0

func setup(gameplay: Node) -> void:
    _g = gameplay
    _board = get_parent()
    _rng.randomize()
    add_to_group("weather")
    add_to_group("status_lines")

## A disruption now, with no warning (the confession's storm on the south lane).
func strike(kind: StringName, target: StringName) -> void:
    var d := PlanetNetwork.roll(_board.links(), _g.shift, _rng, 0.0, {"kind": kind, "target": target})
    if not d.is_empty():
        d.warn = 0.0
        Sound.play(&"wind")

func _process(delta: float) -> void:
    if _g == null or _g.flow.locked:
        return
    var s: GradeState = _g.shift
    var force := {}
    if GradeRules.has(s, &"observation") and not s.seen.has("honest_forecast"):
        force = {"kind": &"storm", "target": &"lane_s"}
    var d := PlanetNetwork.roll(_board.links(), s, _rng, delta, force) if s.seen.has("first_delivery") else {}
    if not d.is_empty() and d.warn > 0.0:
        Sound.play(&"report")
        if not force.is_empty():
            _g.flow.event("honest_forecast")
    for started in PlanetNetwork.tick(s, delta):
        Sound.play(&"wind")
    _t += delta
    _draw()

func status_lines() -> Array[String]:
    var s: GradeState = _g.shift
    var out: Array[String] = []
    var patch := PlanetNetwork.confessed(s)
    for d in s.disruptions:
        var what := {"kind": tr("UI_DISRUPTION_" + String(d.kind).to_upper()), "where": _name(d.target),
            "in": ceili(d.warn), "left": ceili(d.left)}
        if d.warn > 0.0:
            out.append(tr("UI_FORECAST_PATCH" if patch else "UI_NET_FORECAST").format(what))
        else:
            out.append(tr("UI_DISRUPTION").format(what))
    if PlanetNetwork.summary_on(s):
        out.append(tr("UI_SUMMARY").format({"n": s.delivered, "shipments": s.dispatches}))
    return out

func _name(target: StringName) -> String:
    return tr("UI_PLACE_" + String(target).to_upper()) if String(target).begins_with("port") else tr("UI_NAME_" + String(target).to_upper())

func _draw() -> void:
    var list: Array = _g.shift.disruptions
    while _clouds.size() < list.size():
        var c := MeshInstance3D.new()
        var m := SphereMesh.new()
        m.radius = 0.04
        m.height = 0.03
        m.material = StandardMaterial3D.new()
        m.material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
        c.mesh = m
        add_child(c)
        _clouds.append(c)
    for i in _clouds.size():
        var c := _clouds[i]
        c.visible = i < list.size()
        if not c.visible:
            continue
        var d: Dictionary = list[i]
        var mat: StandardMaterial3D = c.mesh.material
        var forecast: bool = d.warn > 0.0
        c.visible = not forecast or PlanetNetwork.forecast_lead(_g.shift) > 0.0
        mat.albedo_color = FORECAST if forecast else CLOUD
        if forecast:
            mat.albedo_color.a = 0.3 + 0.3 * absf(sin(_t * 4.0))
        c.position = _spot(d.target) + Vector3(0, 0.05, 0)

func _spot(target: StringName) -> Vector3:
    var place := _board.get_node_or_null("Places/" + String(target)) as Node3D
    if place != null:
        return place.position
    for l in get_tree().get_nodes_in_group("board_links"):
        if l.id == target:
            var pts: Array[Vector3] = l.points()
            return pts[pts.size() / 2] if pts.size() > 2 else pts[0].lerp(pts[1], 0.5)
    return Vector3.ZERO
