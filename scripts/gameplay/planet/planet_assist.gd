extends Node
## The Planet's automation (level-5-planet.md: Dispatch room and Land branches):
## - "auto_route": when the lit route is closed or gone, the board is relit along the
##   best open chain after `auto_route_delay` seconds (by hand it is at once). With
##   "predictive" it also steers off links a forecast has warned of. Auto-routing
##   rests on the transport summary: after the confession it is blind until PATCH's
##   hand log brings the summary back (PlanetNetwork.auto_routing_on).
## - "auto_dispatch": a load leaves by itself once it fills the ship's free hold, or
##   after AUTO_HOLD seconds; a SEND by hand pays the manual bonus.
## Nothing runs while the flow is locked.

const AUTO_HOLD := 8.0

var _g: Node
var _route_t := 0.0
var _hold_t := 0.0

func setup(gameplay: Node) -> void:
    _g = gameplay

func _process(delta: float) -> void:
    if _g == null or _g.flow.locked:
        return
    var s: GradeState = _g.shift
    var board := get_tree().get_first_node_in_group("dispatch_board")
    if PlanetNetwork.auto_routing_on(s):
        _auto_route(board, s, delta)
    if GradeRules.has(s, &"auto_dispatch"):
        _auto_send(board, s, delta)

func _auto_route(board: Node, s: GradeState, delta: float) -> void:
    var links: Array = board.links()
    var avoid := PlanetNetwork.closed_links(links, s)
    if GradeRules.has(s, &"predictive"):
        avoid.merge(PlanetNetwork.forecast_targets(s))
    var lit := PlanetRules.route(links, s, false)
    var bad := lit.is_empty() or lit.any(func(l: Dictionary) -> bool: return avoid.has(l.id) or avoid.has(l.to) or avoid.has(l.from))
    _route_t = _route_t + delta if bad else 0.0
    if _route_t < GradeRules.value(s, &"auto_route_delay", 6.0):
        return
    _route_t = 0.0
    var best := PlanetNetwork.best_chain(links, s, avoid)
    if not best.is_empty():
        PlanetNetwork.light(best, s)
        Sound.play(&"press")

func _auto_send(board: Node, s: GradeState, delta: float) -> void:
    var n := PlanetRules.load_size(s)
    var full := mini(int(GradeRules.value(s, &"ship_cap", 12.0)), PlanetRules.free_trucks(s) * int(GradeRules.value(s, &"truck_cap", 6.0)))
    _hold_t = _hold_t + delta if n > 0 and not board.route.is_empty() else 0.0
    if n <= 0 or board.route.is_empty() or (n < full and _hold_t < AUTO_HOLD):
        return
    _hold_t = 0.0
    var sh := PlanetRules.send(board.route, s, false)
    if not sh.is_empty():
        Sound.play(&"send_horn")
        EventLog.log_event("send", {"count": sh.count, "pay": sh.pay, "auto": true})
        get_tree().get_first_node_in_group("fault").maybe_break(sh.via)
