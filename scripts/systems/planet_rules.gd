class_name PlanetRules
extends RefCounted
## Grade 05 (Planet) transport rules, pure and testable (level-5-sheet.md). The network
## is a list of link dicts {id, from, to, kind (road|sea), length, cost, cap, unlock}
## read from the dispatch board. A route is the fastest chain of lit, unlocked links
## with free capacity from the Works to the citadel. A shipment {roads, seas, count,
## pay, trucks, road, port, sea, t, paid} drives the roads, waits `port_time` at the
## port (`via`), sails, and is paid on arrival (`pay`, fixed when it was sent, with the
## manual bonus); its trucks come back after 2 × road, its ship after road + port +
## 2 × sea. A disruption (PlanetNetwork) closes links and stops a shipment on them; a
## broken truck, ship or crane (state.broken) is one vehicle fewer or a slow port.
## Every number is a GradeDef.base_stats entry.

const WORKS := &"works"
const CITADEL := &"citadel"

static func leg_time(link: Dictionary, state: GradeState) -> float:
    var speed := GradeRules.value(state, &"truck_speed" if link.kind == &"road" else &"ship_speed", 1.0)
    return link.length / maxf(speed, 0.01)

static func unlocked(link: Dictionary, state: GradeState) -> bool:
    return link.get("unlock", 0) <= int(GradeRules.value(state, &"routes", 0.0))

## Shipments on each link right now (id -> count): roads while driving out, sea
## lanes while sailing out.
static func busy_links(state: GradeState) -> Dictionary:
    var out := {}
    for sh in state.shipments:
        var ids: Array = []
        if sh.t < sh.road:
            ids = sh.roads
        elif sh.t >= sh.road + sh.port and sh.t < sh.road + sh.port + sh.sea:
            ids = sh.seas
        for id in ids:
            out[id] = out.get(id, 0) + 1
    return out

## The fastest chain of usable links from `from` to `to` (Dijkstra on leg time), or [].
## With `free_only` false, links at their capacity or closed count as usable (is a
## route only busy or closed?). Sea lanes carry `lane_cap` more at once.
static func route(links: Array, state: GradeState, free_only: bool = true, from: StringName = WORKS, to: StringName = CITADEL) -> Array:
    var busy := busy_links(state) if free_only else {}
    var closed := PlanetNetwork.closed_links(links, state) if free_only else {}
    var usable := links.filter(func(l: Dictionary) -> bool:
        return (state.links_on.get(l.id, false) and unlocked(l, state) and not closed.has(l.id)
            and busy.get(l.id, 0) < cap(l, state)))
    var dist := {from: 0.0}
    var prev := {}
    var open: Array = [from]
    var done := {}
    while not open.is_empty():
        open.sort_custom(func(a: StringName, b: StringName) -> bool: return dist[a] < dist[b])
        var at: StringName = open.pop_front()
        if at == to:
            break
        done[at] = true
        for l in usable:
            if l.from != at or done.has(l.to):
                continue
            var d: float = dist[at] + leg_time(l, state)
            if d < dist.get(l.to, INF):
                dist[l.to] = d
                prev[l.to] = l
                if not l.to in open:
                    open.append(l.to)
    if not prev.has(to):
        return []
    var out := []
    var back: StringName = to
    while back != from:
        out.push_front(prev[back])
        back = prev[back].from
    return out

static func cap(l: Dictionary, state: GradeState) -> int:
    return l.get("cap", 1) + (int(GradeRules.value(state, &"lane_cap", 0.0)) if l.kind == &"sea" else 0)

static func legs(r: Array, state: GradeState) -> Dictionary:
    var out := {"road": 0.0, "sea": 0.0, "port": 0.0}
    for l in r:
        out[String(l.kind)] += leg_time(l, state)
    if out.sea > 0.0 and out.road > 0.0:
        out.port = GradeRules.value(state, &"port_time", 3.0) * (3.0 if state.broken == &"crane" else 1.0)
    return out

static func route_time(r: Array, state: GradeState) -> float:
    var g := legs(r, state)
    return g.road + g.port + g.sea

static func route_cost(r: Array) -> float:
    var c := 0.0
    for l in r:
        c += l.cost
    return c

static func free_trucks(state: GradeState) -> int:
    var out := int(GradeRules.value(state, &"trucks", 1.0)) - (1 if state.broken == &"truck" else 0)
    for sh in state.shipments:
        if sh.t < 2.0 * sh.road:
            out -= sh.trucks
    return out

static func free_ships(state: GradeState) -> int:
    var out := int(GradeRules.value(state, &"ships", 1.0)) - (1 if state.broken == &"ship" else 0)
    for sh in state.shipments:
        if sh.t < sh.road + sh.port + 2.0 * sh.sea:
            out -= 1
    return out

## Batteries the next shipment can take: what waits, at most one ship's hold and what
## the free trucks carry.
static func load_size(state: GradeState) -> int:
    if free_ships(state) < 1:
        return 0
    var truck_cap := int(GradeRules.value(state, &"truck_cap", 6.0))
    return mini(state.waiting, mini(int(GradeRules.value(state, &"ship_cap", 12.0)), free_trucks(state) * truck_cap))

## Paid on arrival: each battery's value, less the route's cost (never below 0).
static func payout(count: int, r: Array, state: GradeState) -> float:
    return maxf(0.0, count * GradeRules.value(state, &"battery_value", 5.0) - route_cost(r))

## The manifest's values for the visor (UI_MANIFEST).
static func manifest(r: Array, state: GradeState) -> Dictionary:
    var n := load_size(state)
    return {"load": n, "cap": int(GradeRules.value(state, &"ship_cap", 12.0)), "eta": roundi(route_time(r, state)),
        "value": roundi(payout(n, r, state)), "cost": roundi(route_cost(r))}

## Send the next load along `r` (by hand, or by automation when `manual` is false):
## {} when the route is empty or nothing can go.
static func send(r: Array, state: GradeState, manual: bool = true) -> Dictionary:
    var n := load_size(state)
    if r.is_empty() or n <= 0:
        return {}
    var g := legs(r, state)
    var truck_cap := int(GradeRules.value(state, &"truck_cap", 6.0))
    var roads := []
    var seas := []
    for l in r:
        (roads if l.kind == &"road" else seas).append(l.id)
    var sh := {"roads": roads, "seas": seas, "count": n, "via": r[0].to if r[0].kind == &"road" else r[0].from,
        "pay": GradeRules.manual_payout(payout(n, r, state), manual, state),
        "trucks": ceili(float(n) / truck_cap) if g.road > 0.0 else 0,
        "road": g.road, "port": g.port, "sea": g.sea, "t": 0.0, "paid": false}
    state.waiting -= n
    state.shipments.append(sh)
    return sh

static func phase(sh: Dictionary) -> StringName:
    if sh.t < sh.road:
        return &"road"
    if sh.t < sh.road + sh.port:
        return &"port"
    if sh.t < sh.road + sh.port + sh.sea:
        return &"sea"
    return &"arrived"

## Time passes for every shipment not stopped by a disruption. Returns those that
## reached the citadel just now (marked paid); a shipment is dropped once its trucks
## and ship are back.
static func advance(state: GradeState, dt: float) -> Array:
    var arrived := []
    for sh in state.shipments:
        if not PlanetNetwork.stops(sh, state):
            sh.t += dt
        if not sh.paid and phase(sh) == &"arrived":
            sh.paid = true
            arrived.append(sh)
    state.shipments.assign(state.shipments.filter(func(sh: Dictionary) -> bool:
        return not sh.paid or sh.t < maxf(2.0 * sh.road, sh.road + sh.port + 2.0 * sh.sea)))
    return arrived
