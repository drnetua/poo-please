class_name RefineryOffline
extends RefCounted
## Offline progress for a resumed Refinery shift (glossary rule 19: minimal). Only a
## fully automated line works while away (auto-loading, auto-tuning, auto-transfer,
## auto-dispatch), for at most CAP seconds, balanced process at medium feed, tuned by
## the automatic tuner, heat ignored. A coolant leak stops it unless PATCH repairs by
## himself. Waiting crates are used first, then the inflow. Only full racks go out.
## Returns {runs, racks, payout (tokens earned, plan bonuses included), key}.

const CAP := 300.0
const FEED := 0.5
const NEEDS := [&"auto_load", &"auto_tune", &"auto_transfer", &"auto_dispatch"]

static func apply(state: GradeState, elapsed: float, rng: RandomNumberGenerator) -> Dictionary:
    var out := {"runs": 0, "racks": 0, "payout": 0.0, "key": "UI_OFFLINE_REFINERY"}
    if elapsed <= 0.0 or NEEDS.any(func(s: StringName) -> bool: return not GradeRules.has(state, s)):
        return out
    var before := state.tokens
    var left := minf(elapsed, CAP)
    var per := RefineryRules.run_seconds(FEED, state) + GradeRules.value(state, &"stabilize_time", 3.0)
    var crates := float(state.hopper)
    while left >= per:
        left -= per
        crates += per * GradeRules.inflow(state) / 60.0
        if crates < 1.0:
            continue
        crates -= 1.0
        var p := PieceState.roll(rng, GradeRules.quality_mean(state), GradeRules.start_contamination(state),
            state.def.source.quality_spread)
        var spot := RefineryRules.sweet_spot(p)
        var m := RefineryRules.tune_match(RefineryRules.auto_dial(spot, state), spot, state)
        var made := RefineryRules.cells(RefineryRules.run_result(p, FEED, m, 0.5, state), state)
        if state.rack.size() + made.count > RefineryRules.rack_capacity(state):
            var r := RefineryRules.rack_report(state.rack, state)
            state.tokens += r.payout
            Plans.on_hand_in(state, r.cells)
            state.rack.clear()
            state.sealed.erase(&"rack")
            state.dispatches += 1
            out.racks += 1
        for i in made.count:
            state.rack.append(made["class"])
        out.runs += 1
        if rng.randf() < GradeRules.value(state, &"leak_chance", 0.1):
            if not GradeRules.has(state, &"patch_auto"):
                break
            left -= GradeRules.value(state, &"repair_time", 8.0)
    state.hopper = mini(int(crates), int(GradeRules.value(state, &"hopper_capacity", 4.0)))
    out.payout = state.tokens - before
    return out
