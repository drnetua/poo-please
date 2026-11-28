extends SceneTree
## Headless balance sim for the Planet (Grade 05). Reads the board's links from the
## blockout scene (without instancing it), then a modelled player: lights the route
## that pays best per minute (payout per battery over the time the ship is out), holds
## until a full load can go or HOLD seconds pass, walks to E and sends (TRIP + SEND s),
## and buys the cheapest affordable step on a shop trip (2 × TRIP). Prints the minute
## of each purchase. Run: godot --headless -s res://tests/sim/planet_sim.gd

const DT := 0.25
const TRIP := 2.0
const SEND := 1.5
const HOLD := 20.0

var s: GradeState
var links := []
var t := 0.0
var due := 0.0

func _init() -> void:
    var def: GradeDef = load(GradeDef.PATH % 5)
    s = GradeState.new(def)
    links = _links(def.blockout_scene.get_state())
    var shop := Shop.new(def, s)
    var bought := 0
    var sent := 0
    var held := 0.0
    print("grade 5 (Planet)")
    while not s.has(def.key_upgrade) and t < 3.0 * 3600.0:
        _wait(DT)
        var r := _best_route()
        var full := mini(int(GradeRules.value(s, &"ship_cap", 12.0)), PlanetRules.free_trucks(s) * int(GradeRules.value(s, &"truck_cap", 6.0)))
        var n := PlanetRules.load_size(s)
        held = held + DT if n > 0 else 0.0
        if n > 0 and (n >= full or held >= HOLD):
            _wait(TRIP + SEND)
            PlanetRules.send(r, s)
            sent += 1
            held = 0.0
        var avail := shop.available_steps()
        avail.sort_custom(func(a: UpgradeDef, b: UpgradeDef) -> bool: return a.cost < b.cost)
        if not avail.is_empty() and s.tokens >= avail[0].cost:
            _wait(2.0 * TRIP)
            if shop.buy(avail[0]):
                bought += 1
                print("  %5.1f min  BOUGHT %-20s %6.0f  (balance %.0f, shipments %d)" % [t / 60.0, avail[0].id, avail[0].cost, s.tokens, sent])
    print("FINAL ACCELERATION at %.1f min after %d purchases, %d shipments" % [t / 60.0, bought, sent])
    quit(0)

## Time passes: batteries reach the Works, shipments move, arrivals pay.
func _wait(dt: float) -> void:
    t += dt
    due += dt * GradeRules.inflow(s) / 60.0
    while due >= 1.0:
        due -= 1.0
        s.waiting = mini(s.waiting + 1, int(GradeRules.value(s, &"works_storage", 24.0)))
    for sh in PlanetRules.advance(s, dt):
        s.tokens += sh.pay

## Light the chain that pays most per second of ship time (a full load).
func _best_route() -> Array:
    var best := []
    var best_rate := -1.0
    for road in links.filter(func(l: Dictionary) -> bool: return l.kind == &"road"):
        for lane in links.filter(func(l: Dictionary) -> bool: return l.kind == &"sea" and l.from == road.to):
            if not PlanetRules.unlocked(road, s):
                continue
            var r := [road, lane]
            var g := PlanetRules.legs(r, s)
            var rate: float = PlanetRules.payout(int(GradeRules.value(s, &"ship_cap", 12.0)), r, s) / (g.road + g.port + 2.0 * g.sea)
            if rate > best_rate:
                best_rate = rate
                best = r
    s.links_on.clear()
    for l in best:
        s.links_on[l.id] = true
    return PlanetRules.route(links, s)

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
