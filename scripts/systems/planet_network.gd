class_name PlanetNetwork
extends RefCounted
## Grade 05 (Planet) disruptions and the network's eye, pure and testable
## (level-5-sheet.md, level-5-planet.md).
## - A disruption {kind, target, warn, left}: a storm on a sea lane, road works on a
##   road, a congested port (target: the port). It starts after `warn` seconds (the
##   forecast's lead) and lasts `left` seconds. While on, its links are closed and a
##   shipment on them stands still; nothing is lost.
## - The eye: PATCH's forecast and transport summary come from Management's network.
##   After the confession (seen "confession") both are gone; the PATCH (alone) steps
##   bring back a late forecast (observation), the summary (hand log) and an honest
##   forecast. Auto-routing rests on the summary. Until the network is restored,
##   disruptions come twice as often.

const KINDS := [&"storm", &"repairs", &"congestion"]

static func confessed(s: GradeState) -> bool:
    return s.seen.has("confession")

static func restored(s: GradeState) -> bool:
    return confessed(s) and GradeRules.has(s, &"honest_forecast")

## Seconds of warning before a disruption (0: none).
static func forecast_lead(s: GradeState) -> float:
    if confessed(s):
        if GradeRules.has(s, &"honest_forecast"):
            return GradeRules.value(s, &"honest_lead", 10.0)
        return GradeRules.value(s, &"observation_lead", 4.0) if GradeRules.has(s, &"observation") else 0.0
    return GradeRules.value(s, &"forecast_lead", 20.0) if GradeRules.has(s, &"forecast") else 0.0

static func summary_on(s: GradeState) -> bool:
    return GradeRules.has(s, &"hand_log") if confessed(s) else GradeRules.has(s, &"summary")

static func auto_routing_on(s: GradeState) -> bool:
    return GradeRules.has(s, &"auto_route") and summary_on(s)

## Link ids closed by disruptions that are on now.
static func closed_links(links: Array, s: GradeState) -> Dictionary:
    var out := {}
    for d in s.disruptions:
        if d.warn > 0.0:
            continue
        if d.kind == &"congestion":
            for l in links:
                if l.from == d.target or l.to == d.target:
                    out[l.id] = true
        else:
            out[d.target] = true
    return out

## Link and port ids a forecast has warned of (disruptions not yet on).
static func forecast_targets(s: GradeState) -> Dictionary:
    var out := {}
    if forecast_lead(s) <= 0.0:
        return out
    for d in s.disruptions:
        if d.warn > 0.0:
            out[d.target] = true
    return out

## A shipment standing still: on a closed road or lane, or waiting at a congested port.
static func stops(sh: Dictionary, s: GradeState) -> bool:
    var at: StringName = PlanetRules.phase(sh)
    for d in s.disruptions:
        if d.warn > 0.0:
            continue
        if d.kind == &"congestion":
            if at == &"port" and d.target == sh.get("via", &""):
                return true
        elif (at == &"road" and d.target in sh.roads) or (at == &"sea" and d.target in sh.seas):
            return true
    return false

## Maybe a new disruption this tick (at most `max_disruptions` at once): its kind is
## random, its target an unlocked lane, road or port. `force` names {kind, target}
## and comes regardless of the limit.
static func roll(links: Array, s: GradeState, rng: RandomNumberGenerator, dt: float, force: Dictionary = {}) -> Dictionary:
    var limit := int(GradeRules.value(s, &"max_disruptions", 1.0)) + (1 if confessed(s) and not restored(s) else 0)
    if s.disruptions.size() >= limit and force.is_empty():
        return {}
    var d := force.duplicate()
    if d.is_empty():
        var rate := GradeRules.value(s, &"disruption_rate", 0.6) * (2.0 if confessed(s) and not restored(s) else 1.0)
        if rng.randf() >= rate * dt / 60.0:
            return {}
        d = _pick(links, s, rng)
        if d.is_empty():
            return {}
    d.warn = forecast_lead(s)
    d.left = GradeRules.value(s, &"disruption_time", 25.0)
    s.disruptions.append(d)
    return d

static func _pick(links: Array, s: GradeState, rng: RandomNumberGenerator) -> Dictionary:
    var open := links.filter(func(l: Dictionary) -> bool: return PlanetRules.unlocked(l, s))
    var kind: StringName = KINDS[rng.randi() % KINDS.size()]
    var pool := []
    if kind == &"congestion":
        for l in open:
            if l.kind == &"road" and not l.to in pool:
                pool.append(l.to)
    else:
        pool = open.filter(func(l: Dictionary) -> bool: return l.kind == (&"sea" if kind == &"storm" else &"road")).map(
            func(l: Dictionary) -> StringName: return l.id)
    pool = pool.filter(func(t: StringName) -> bool: return not s.disruptions.any(func(x: Dictionary) -> bool: return x.target == t))
    if pool.is_empty():
        return {}
    return {"kind": kind, "target": pool[rng.randi() % pool.size()]}

## Time passes for every disruption. Returns those that came on just now; the ones
## that ran out are dropped.
static func tick(s: GradeState, dt: float) -> Array:
    var started := []
    for d in s.disruptions:
        if d.warn > 0.0:
            d.warn -= dt
            if d.warn <= 0.0:
                started.append(d)
        else:
            d.left -= dt
    s.disruptions.assign(s.disruptions.filter(func(d: Dictionary) -> bool: return d.warn > 0.0 or d.left > 0.0))
    return started

## Every simple chain of unlocked links from the Works to the citadel.
static func chains(links: Array, s: GradeState, at: StringName = PlanetRules.WORKS, seen: Array = []) -> Array:
    if at == PlanetRules.CITADEL:
        return [[]]
    var out := []
    for l in links:
        if l.from != at or l.to in seen or not PlanetRules.unlocked(l, s):
            continue
        for rest in chains(links, s, l.to, seen + [at]):
            out.append([l] + rest)
    return out

## The chain that pays most per second of ship time with a full load, using no link
## in `avoid` (ids of links or ports); [] when every chain is blocked.
static func best_chain(links: Array, s: GradeState, avoid: Dictionary = {}) -> Array:
    var best := []
    var best_rate := -1.0
    var full := int(GradeRules.value(s, &"ship_cap", 12.0))
    for c in chains(links, s):
        if c.any(func(l: Dictionary) -> bool: return avoid.has(l.id) or avoid.has(l.to) or avoid.has(l.from)):
            continue
        var g := PlanetRules.legs(c, s)
        var rate: float = PlanetRules.payout(full, c, s) / maxf(g.road + g.port + 2.0 * g.sea, 0.1)
        if rate > best_rate:
            best_rate = rate
            best = c
    return best

## Light exactly the links of chain `c` (auto-routing, the sim).
static func light(c: Array, s: GradeState) -> void:
    s.links_on.clear()
    for l in c:
        s.links_on[l.id] = true
