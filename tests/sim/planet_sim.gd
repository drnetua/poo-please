extends SceneTree
## Headless balance sim for the Planet (Grade 05). Reads the board's links from the
## blockout scene (without instancing it). Disruptions come and go (PlanetNetwork),
## shipments stand still on closed links, sends may break a truck, ship or crane.
## A modelled player:
## - lights the chain that pays best per ship-minute around what is closed (and what a
##   forecast warned of, with predictive planning); by hand that costs REROUTE seconds
##   once a change is needed, auto-routing does it after its delay while it can see;
## - holds until a full load can go or HOLD seconds pass, then walks to E and sends
##   (TRIP + SEND s) — or auto-dispatch sends it;
## - calls PATCH or clears a breakdown by hand (HAND_CLEAR s) until his rounds;
## - sits through the confession (CONFESSION s) once enough steps are bought;
## - buys the cheapest affordable step on a shop trip (2 × TRIP).
## Prints the minute of each purchase. Run: godot --headless -s res://tests/sim/planet_sim.gd

const DT := 0.25
const TRIP := 2.0
const SEND := 1.5
const HOLD := 20.0
const AUTO_HOLD := 8.0
const REROUTE := 2.0
const HAND_CLEAR := 4.0
const CONFESSION := 60.0

var s: GradeState
var links := []
var t := 0.0
var due := 0.0
var rng := RandomNumberGenerator.new()
var broken_t := 0.0
var route_wait := 0.0

func _init() -> void:
    var def: GradeDef = load(GradeDef.PATH % 5)
    s = GradeState.new(def)
    rng.seed = 5
    links = _links(def.blockout_scene.get_state())
    var shop := Shop.new(def, s)
    var bought := 0
    var sent := 0
    var held := 0.0
    var confessed_at := 0.0
    print("grade 5 (Planet)")
    while not s.has(def.key_upgrade) and t < 3.0 * 3600.0:
        _wait(DT)
        if not PlanetNetwork.confessed(s) and s.bought.size() >= int(GradeRules.value(s, &"confession_at", 18.0)):
            _wait(CONFESSION)
            s.seen["confession"] = true
            PlanetNetwork.roll(links, s, rng, 0.0, {"kind": &"storm", "target": &"lane_s"})
            s.disruptions[-1].warn = 0.0
            confessed_at = t
        _route()
        var auto := GradeRules.has(s, &"auto_dispatch")
        var r := PlanetRules.route(links, s)
        var full := mini(int(GradeRules.value(s, &"ship_cap", 12.0)), PlanetRules.free_trucks(s) * int(GradeRules.value(s, &"truck_cap", 6.0)))
        var n := PlanetRules.load_size(s)
        held = held + DT if n > 0 and not r.is_empty() else 0.0
        if n > 0 and not r.is_empty() and (n >= full or held >= (AUTO_HOLD if auto else HOLD)):
            if not auto:
                _wait(TRIP + SEND)
            var sh := PlanetRules.send(PlanetRules.route(links, s), s, not auto)
            if not sh.is_empty():
                sent += 1
                _maybe_break()
            held = 0.0
        var avail := shop.available_steps()
        avail.sort_custom(func(a: UpgradeDef, b: UpgradeDef) -> bool: return a.cost < b.cost)
        if not avail.is_empty() and s.tokens >= avail[0].cost:
            _wait(2.0 * TRIP)
            if shop.buy(avail[0]):
                bought += 1
                print("  %5.1f min  BOUGHT %-24s %6.0f  (balance %.0f, delivered %d)" % [t / 60.0, avail[0].id, avail[0].cost, s.tokens, s.delivered])
    print("confession at %.1f min" % (confessed_at / 60.0))
    print("FINAL ACCELERATION at %.1f min after %d purchases, %d shipments, %d batteries" % [t / 60.0, bought, sent, s.delivered])
    quit(0)

## Time passes: batteries reach the Works, disruptions come and go, shipments move,
## arrivals pay, a breakdown is worked off.
func _wait(dt: float) -> void:
    while dt > 0.0:
        var step := minf(dt, DT)
        dt -= step
        t += step
        due += step * GradeRules.inflow(s) / 60.0
        while due >= 1.0:
            due -= 1.0
            s.waiting = mini(s.waiting + 1, int(GradeRules.value(s, &"works_storage", 24.0)))
        PlanetNetwork.roll(links, s, rng, step)
        PlanetNetwork.tick(s, step)
        for sh in PlanetRules.advance(s, step):
            s.tokens += sh.pay
            s.delivered += sh.count
            s.dispatches += 1
            Plans.on_hand_in(s, sh.count)
        if s.broken != &"":
            broken_t -= step
            if broken_t <= 0.0:
                s.broken = &""

## Keep the best open chain lit: by hand (REROUTE s of the player's time) or by
## auto-routing (after its delay) while it can see.
func _route() -> void:
    var avoid := PlanetNetwork.closed_links(links, s)
    if GradeRules.has(s, &"predictive") and PlanetNetwork.auto_routing_on(s):
        avoid.merge(PlanetNetwork.forecast_targets(s))
    var lit := PlanetRules.route(links, s, false)
    var bad := lit.is_empty() or lit.any(func(l: Dictionary) -> bool: return avoid.has(l.id))
    var best := PlanetNetwork.best_chain(links, s, avoid)
    var better := not best.is_empty() and best.map(func(l: Dictionary) -> StringName: return l.id) != lit.map(func(l: Dictionary) -> StringName: return l.id)
    if not better:
        route_wait = 0.0
        return
    if PlanetNetwork.auto_routing_on(s):
        if not bad:
            return
        route_wait += DT
        if route_wait >= GradeRules.value(s, &"auto_route_delay", 6.0):
            PlanetNetwork.light(best, s)
            route_wait = 0.0
    else:
        _wait(REROUTE)
        PlanetNetwork.light(best, s)

func _maybe_break() -> void:
    if s.broken != &"" or rng.randf() >= GradeRules.value(s, &"fault_chance", 0.04):
        return
    s.broken = [&"truck", &"ship", &"crane"][rng.randi() % 3]
    broken_t = GradeRules.value(s, &"repair_time", 8.0)
    if not GradeRules.has(s, &"patch_auto"):
        _wait(HAND_CLEAR)

func _links(state: SceneState) -> Array:
    var out := []
    for i in state.get_node_count():
        var p := {}
        for j in state.get_node_property_count(i):
            p[state.get_node_property_name(i, j)] = state.get_node_property_value(i, j)
        if p.has("id") and p.has("kind"):
            out.append({"id": p.id, "from": p.from, "to": p.to, "kind": StringName(p.kind), "length": p.get("length", 10.0),
                "cost": p.get("cost", 2.0), "cap": p.get("cap", 1), "unlock": p.get("unlock", 0)})
    return out
