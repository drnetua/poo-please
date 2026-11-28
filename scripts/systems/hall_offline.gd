class_name HallOffline
extends RefCounted
## Offline progress for a resumed Hall shift (glossary rule 19: minimal). Only a fully
## automated line works while away (auto scan, classification, release, seal and
## dispatch), for at most CAP seconds, at the slower of inflow and the release rate.
## Readings are the automatic (noisy) ones; a container sent to Cleaning is washed
## once and re-sorted, else it goes Standard. A jam stops everything unless PATCH
## repairs by himself, which costs repair_time. Only full crates go out.
## Returns {containers, crates, payout (tokens earned, plan bonuses included), key}.

const CAP := 300.0   ## Same as Grade 01's arm wind: minimal (glossary rule 19).
const NEEDS := [&"auto_scan", &"auto_sort", &"auto_release", &"auto_seal", &"auto_dispatch"]

static func apply(state: GradeState, elapsed: float, rng: RandomNumberGenerator) -> Dictionary:
    var out := {"containers": 0, "crates": 0, "payout": 0.0, "key": "UI_OFFLINE_HALL"}
    if elapsed <= 0.0 or NEEDS.any(func(s: StringName) -> bool: return not GradeRules.has(state, s)):
        return out
    for lane in HallRules.CRATE_LANES:
        if not state.crates.has(lane):
            var empty: Array[PieceState] = []
            state.crates[lane] = empty
    var per := maxf(60.0 / maxf(HallRules.inflow(state), 0.01), GradeRules.value(state, &"release_time", 2.0))
    var left := minf(elapsed, CAP)
    var before := state.tokens
    while left >= per:
        left -= per
        var p := PieceState.roll(rng, GradeRules.quality_mean(state), GradeRules.start_contamination(state),
            state.def.source.quality_spread)
        var lane := HallRules.auto_lane(HallRules.auto_read(p, state, rng), state)
        if lane == HallRules.CLEANING:
            HallRules.clean(p, state)
            lane = HallRules.auto_lane(HallRules.auto_read(p, state, rng), state)
            lane = HallRules.STANDARD if lane == HallRules.CLEANING else lane
        state.crates[lane].append(p)
        out.containers += 1
        if state.crates[lane].size() >= HallRules.crate_capacity(state):
            var r := HallRules.crate_report(state.crates[lane], lane, state)
            state.tokens += r.payout
            Plans.on_hand_in(state, r.containers)
            var empty: Array[PieceState] = []
            state.crates[lane] = empty
            state.sealed.erase(lane)
            state.dispatches += 1
            out.crates += 1
        if rng.randf() < GradeRules.value(state, &"jam_chance", 0.04):
            if not GradeRules.has(state, &"patch_auto"):
                break
            left -= GradeRules.value(state, &"repair_time", 8.0)
    out.payout = state.tokens - before
    return out
