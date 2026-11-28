extends RefCounted
## PlanetRules: the route is the fastest chain of lit links; a dark, full or locked
## link breaks it; time and cost add up; the load is capped by what waits, the ship
## and the trucks; a part load pays less per battery; a shipment drives, waits at the
## port, sails, is paid once on arrival, and frees its truck and ship on return.
## Also: the secret shot follows the finale only with all three pieces.

const LINKS := [
    {"id": &"road_n", "from": &"works", "to": &"port_n", "kind": &"road", "length": 6.0, "cost": 5.0, "cap": 1, "unlock": 0},
    {"id": &"road_s", "from": &"works", "to": &"port_s", "kind": &"road", "length": 14.0, "cost": 2.0, "cap": 1, "unlock": 0},
    {"id": &"coast", "from": &"works", "to": &"port_s", "kind": &"road", "length": 4.0, "cost": 3.0, "cap": 1, "unlock": 1},
    {"id": &"lane_n", "from": &"port_n", "to": &"citadel", "kind": &"sea", "length": 12.0, "cost": 5.0, "cap": 1, "unlock": 0},
    {"id": &"lane_s", "from": &"port_s", "to": &"citadel", "kind": &"sea", "length": 10.0, "cost": 2.0, "cap": 1, "unlock": 0},
]

func _ids(r: Array) -> Array:
    return r.map(func(l: Dictionary) -> StringName: return l.id)

func run(t: Callable) -> void:
    var def: GradeDef = load(GradeDef.PATH % 5)
    var s := GradeState.new(def)
    t.call(PlanetRules.route(LINKS, s).is_empty(), "no lit link: no route")
    for id in [&"road_n", &"road_s", &"coast", &"lane_n", &"lane_s"]:
        s.links_on[id] = true
    t.call(_ids(PlanetRules.route(LINKS, s)) == [&"road_n", &"lane_n"], "the fastest lit chain (north, 18 s against 24 s)")
    s.links_on[&"lane_n"] = false
    t.call(_ids(PlanetRules.route(LINKS, s)) == [&"road_s", &"lane_s"], "a dark link: the route goes south")
    s.bought[&"coast_road"] = true   # routes 1: the coast road opens
    t.call(_ids(PlanetRules.route(LINKS, s)) == [&"coast", &"lane_s"], "an unlocked link joins the route")
    s.bought.erase(&"coast_road")
    s.links_on[&"lane_s"] = false
    t.call(PlanetRules.route(LINKS, s).is_empty(), "both lanes dark: no route")
    s.links_on[&"lane_n"] = true
    var r := PlanetRules.route(LINKS, s)
    t.call(is_equal_approx(PlanetRules.route_time(r, s), 6.0 + 3.0 + 12.0) and PlanetRules.route_cost(r) == 10.0,
        "time is legs plus the port; cost is the links' costs")

    t.call(PlanetRules.load_size(s) == 0, "nothing waiting: nothing to load")
    s.waiting = 20
    t.call(PlanetRules.load_size(s) == 6, "one truck carries six")
    s.bought[&"second_truck"] = true
    t.call(PlanetRules.load_size(s) == 12, "two trucks fill the ship")
    var full := PlanetRules.payout(12, r, s) / 12.0
    var part := PlanetRules.payout(4, r, s) / 4.0
    t.call(full > part and PlanetRules.payout(1, r, s) == 0.0, "a part load pays less per battery; never below zero")
    var m := PlanetRules.manifest(r, s)
    t.call(m.load == 12 and m.cap == 12 and m.eta == 21 and m.value == roundi(PlanetRules.payout(12, r, s)), "manifest values")

    var sh := PlanetRules.send(r, s)
    t.call(sh.count == 12 and sh.trucks == 2 and s.waiting == 8 and PlanetRules.free_trucks(s) == 0
        and PlanetRules.free_ships(s) == 0 and PlanetRules.load_size(s) == 0, "sending takes the load, both trucks and the ship")
    t.call(PlanetRules.route(LINKS, s).is_empty() and not PlanetRules.route(LINKS, s, false).is_empty(),
        "a full link closes the route while the shipment is on it (the route is only busy)")
    t.call(PlanetRules.phase(sh) == &"road" and PlanetRules.advance(s, 7.0).is_empty() and PlanetRules.phase(sh) == &"port",
        "it drives, then waits at the port")
    t.call(PlanetRules.advance(s, 3.0).is_empty() and PlanetRules.phase(sh) == &"sea" and PlanetRules.free_trucks(s) == 0,
        "it sails; the trucks are still driving back")
    t.call(PlanetRules.advance(s, 2.0).is_empty() and PlanetRules.free_trucks(s) == 2, "the trucks are back after twice the road")
    var arrived := PlanetRules.advance(s, 9.0)
    t.call(arrived.size() == 1 and arrived[0] == sh and sh.paid and PlanetRules.free_ships(s) == 0, "it arrives once; the ship sails back")
    t.call(PlanetRules.advance(s, 12.0).is_empty() and s.shipments.is_empty() and PlanetRules.free_ships(s) == 1,
        "the ship is back; the shipment is done")
    t.call(PlanetRules.send([], s).is_empty(), "no route: nothing is sent")

    var p := ProfileState.new()
    p.found_secret(&"lerato")
    p.found_secret(&"tarek")
    t.call(def.cutscenes_after(p).is_empty(), "two pieces: no secret shot")
    p.found_secret(&"circle")
    var after := def.cutscenes_after(p)
    t.call(after.size() == 1 and after[0].id == &"cutscene_07", "all three pieces: the secret shot follows the finale")
    t.call((load(GradeDef.PATH % 4) as GradeDef).cutscenes_after(p).is_empty(), "other grades have no secret shot")
