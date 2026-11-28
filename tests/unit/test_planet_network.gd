extends RefCounted
## PlanetNetwork: a disruption on closes its links and stops shipments on them; a
## congested port stops the transfer; a forecast warns ahead and the confession takes
## it away until PATCH's own steps bring it back; auto-routing rests on the summary;
## best_chain avoids closed links; extra lane capacity; broken vehicles and cranes;
## the manual bonus is fixed at the send; minimal offline needs a network that runs
## by itself.

const LINKS := [
    {"id": &"road_n", "from": &"works", "to": &"port_n", "kind": &"road", "length": 6.0, "cost": 5.0, "cap": 1, "unlock": 0},
    {"id": &"road_s", "from": &"works", "to": &"port_s", "kind": &"road", "length": 14.0, "cost": 2.0, "cap": 1, "unlock": 0},
    {"id": &"lane_n", "from": &"port_n", "to": &"citadel", "kind": &"sea", "length": 12.0, "cost": 5.0, "cap": 1, "unlock": 0},
    {"id": &"lane_s", "from": &"port_s", "to": &"citadel", "kind": &"sea", "length": 10.0, "cost": 2.0, "cap": 1, "unlock": 0},
]

func _ids(r: Array) -> Array:
    return r.map(func(l: Dictionary) -> StringName: return l.id)

func _buy(s: GradeState, ids: Array) -> void:
    for id in ids:
        s.bought[StringName(id)] = true

func run(t: Callable) -> void:
    var def: GradeDef = load(GradeDef.PATH % 5)
    var s := GradeState.new(def)
    var rng := RandomNumberGenerator.new()
    rng.seed = 5
    for id in [&"road_n", &"road_s", &"lane_n", &"lane_s"]:
        s.links_on[id] = true
    t.call(_ids(PlanetRules.route(LINKS, s)) == [&"road_n", &"lane_n"], "open network: the north route")

    var d := PlanetNetwork.roll(LINKS, s, rng, 0.0, {"kind": &"storm", "target": &"lane_n"})
    t.call(d.warn == 0.0 and d.left > 0.0 and PlanetNetwork.closed_links(LINKS, s).has(&"lane_n"), "no forecast: a storm is on at once")
    t.call(_ids(PlanetRules.route(LINKS, s)) == [&"road_s", &"lane_s"], "a storm on the north lane: the route goes south")
    t.call(_ids(PlanetNetwork.best_chain(LINKS, s, PlanetNetwork.closed_links(LINKS, s))) == [&"road_s", &"lane_s"], "best_chain avoids the storm")
    var sh := {"roads": [&"road_n"], "seas": [&"lane_n"], "via": &"port_n", "road": 6.0, "port": 3.0, "sea": 12.0, "t": 10.0, "paid": false,
        "count": 6, "pay": 1.0, "trucks": 1}
    s.shipments.append(sh)
    PlanetRules.advance(s, 2.0)
    t.call(sh.t == 10.0, "a ship on a stormy lane stands still")
    PlanetNetwork.tick(s, 100.0)
    t.call(s.disruptions.is_empty(), "the storm runs out")
    PlanetRules.advance(s, 2.0)
    t.call(sh.t == 12.0, "and the ship sails on")
    s.shipments.clear()
    PlanetNetwork.roll(LINKS, s, rng, 0.0, {"kind": &"congestion", "target": &"port_s"})
    var shut := PlanetNetwork.closed_links(LINKS, s)
    t.call(shut.has(&"road_s") and shut.has(&"lane_s") and not shut.has(&"road_n"), "a congested port closes its links")
    t.call(PlanetNetwork.stops({"roads": [&"road_s"], "seas": [&"lane_s"], "via": &"port_s", "road": 1.0, "port": 3.0, "sea": 5.0, "t": 2.0}, s),
        "a load waiting at a congested port stands still")
    s.disruptions.clear()

    t.call(PlanetNetwork.forecast_lead(s) == 0.0 and not PlanetNetwork.summary_on(s), "no PATCH steps: no forecast, no summary")
    _buy(s, ["patch_weather", "patch_summary", "auto_routing"])
    t.call(PlanetNetwork.forecast_lead(s) > 0.0 and PlanetNetwork.auto_routing_on(s), "PATCH's forecast; auto-routing sees")
    d = PlanetNetwork.roll(LINKS, s, rng, 0.0, {"kind": &"repairs", "target": &"road_n"})
    t.call(d.warn > 0.0 and not PlanetNetwork.closed_links(LINKS, s).has(&"road_n") and PlanetNetwork.forecast_targets(s).has(&"road_n"),
        "forecast: warned before it closes")
    var started := PlanetNetwork.tick(s, d.warn + 0.1)
    t.call(started.size() == 1 and PlanetNetwork.closed_links(LINKS, s).has(&"road_n"), "then it comes on")
    s.disruptions.clear()
    s.seen["confession"] = true
    t.call(PlanetNetwork.forecast_lead(s) == 0.0 and not PlanetNetwork.summary_on(s) and not PlanetNetwork.auto_routing_on(s),
        "after the confession: no forecast, no summary, auto-routing blind")
    _buy(s, ["patch_observation"])
    var late := PlanetNetwork.forecast_lead(s)
    _buy(s, ["patch_log"])
    t.call(late > 0.0 and PlanetNetwork.auto_routing_on(s) and not PlanetNetwork.restored(s), "his own lenses (late); the hand log lets auto-routing see")
    _buy(s, ["patch_honest_forecast"])
    t.call(PlanetNetwork.forecast_lead(s) > late and PlanetNetwork.restored(s), "the honest forecast: the network is restored")

    var lone := GradeState.new(def)
    lone.links_on[&"lane_n"] = true
    var one := [LINKS[2]]
    var sea_only := PlanetRules.route(one, lone, true, &"port_n")
    lone.shipments.append({"roads": [], "seas": [&"lane_n"], "via": &"port_n", "road": 0.0, "port": 0.0, "sea": 12.0, "t": 0.0, "paid": false, "trucks": 0, "count": 1, "pay": 0.0})
    t.call(not sea_only.is_empty() and PlanetRules.route(one, lone, true, &"port_n").is_empty(), "one ship on a lane fills it")
    lone.bought[&"second_berth"] = true
    t.call(not PlanetRules.route(one, lone, true, &"port_n").is_empty(), "a second berth: a second ship fits")

    var b := GradeState.new(def)
    b.bought[&"second_truck"] = true
    b.broken = &"truck"
    t.call(PlanetRules.free_trucks(b) == 1, "a broken truck: one fewer")
    b.broken = &"crane"
    t.call(is_equal_approx(PlanetRules.legs([LINKS[0], LINKS[2]], b).port, 3.0 * GradeRules.value(b, &"port_time", 3.0)), "a broken crane: slow transfers")
    b.broken = &""
    b.waiting = 12
    b.bought[&"automated_convoys"] = true
    var by_hand := PlanetRules.send([LINKS[0], LINKS[2]], b, true)
    b.waiting = 12
    b.shipments.clear()
    var by_auto := PlanetRules.send([LINKS[0], LINKS[2]], b, false)
    t.call(by_hand.pay > by_auto.pay and by_hand.via == &"port_n", "a SEND by hand pays the manual bonus")

    var off := GradeState.new(def)
    off.waiting = 20
    t.call(PlanetOffline.apply(off, 120.0, rng).batteries == 0, "offline: nothing without automation")
    _buy(off, ["automated_convoys", "auto_routing", "patch_summary", "patch_watch"])
    var tokens := off.tokens
    var r := PlanetOffline.apply(off, 10000.0, rng)
    t.call(r.batteries > 0 and off.tokens > tokens and r.key == "UI_OFFLINE_PLANET", "offline: an automated network delivers (%d)" % r.batteries)
