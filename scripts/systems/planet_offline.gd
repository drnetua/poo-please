class_name PlanetOffline
extends RefCounted
## Offline progress for a resumed Planet shift (glossary rule 19: minimal). Only a
## network that runs by itself works while away: auto-dispatch and auto-routing that
## can see (PlanetNetwork.auto_routing_on), for at most CAP seconds. Shipments under
## way arrive and are paid; then each ship makes a trip every CYCLE seconds (at speed
## 1) with what the trucks bring from the Works, at an average route's COST. A
## breakdown stops it unless PATCH repairs by himself. Disruptions are not played out.
## Returns {batteries, payout (plan bonuses included), key}.

const CAP := 300.0
const CYCLE := 30.0
const COST := 6.0

static func apply(state: GradeState, elapsed: float, rng: RandomNumberGenerator) -> Dictionary:
    var out := {"batteries": 0, "payout": 0.0, "key": "UI_OFFLINE_PLANET"}
    if elapsed <= 0.0 or not GradeRules.has(state, &"auto_dispatch") or not PlanetNetwork.auto_routing_on(state):
        return out
    var before := state.tokens
    var left := minf(elapsed, CAP)
    state.disruptions.clear()
    for sh in PlanetRules.advance(state, left):
        _deliver(state, sh.count, sh.pay, out)
    var storage := int(GradeRules.value(state, &"works_storage", 24.0))
    var stock := mini(state.waiting + int(left * GradeRules.inflow(state) / 60.0), storage + int(left * GradeRules.inflow(state) / 60.0))
    var speed := (GradeRules.value(state, &"truck_speed", 1.0) + GradeRules.value(state, &"ship_speed", 1.0)) / 2.0
    var trips := int(left / (CYCLE / maxf(speed, 0.1))) * int(GradeRules.value(state, &"ships", 1.0))
    var per := mini(int(GradeRules.value(state, &"ship_cap", 12.0)), int(GradeRules.value(state, &"trucks", 1.0) * GradeRules.value(state, &"truck_cap", 6.0)))
    for i in trips:
        var n := mini(per, stock)
        if n <= 0:
            break
        if rng.randf() < GradeRules.value(state, &"fault_chance", 0.05) and not GradeRules.has(state, &"patch_auto"):
            break
        stock -= n
        _deliver(state, n, maxf(0.0, n * GradeRules.value(state, &"battery_value", 5.0) - COST), out)
    state.waiting = mini(stock, storage)
    out.payout = state.tokens - before
    return out

static func _deliver(state: GradeState, n: int, pay: float, out: Dictionary) -> void:
    state.tokens += pay
    state.delivered += n
    state.dispatches += 1
    out.batteries += n
    Plans.on_hand_in(state, n)
