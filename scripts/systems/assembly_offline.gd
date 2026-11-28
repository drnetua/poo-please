class_name AssemblyOffline
extends RefCounted
## Offline progress for a resumed Assembly Works shift (glossary rule 19: minimal).
## Only a fully automated line works while away (NEEDS), for at most CAP seconds: the
## sorter fills a frame from fresh cells at the inflow, the automatic balancer brings it
## to its target (never class A), continuous testing runs it and auto-dispatch ships
## it. With PATCH's defect detection defective cells are left out; without it a
## defective cell fails the stand (time lost). A breakdown stops the line unless PATCH
## repairs by himself. Returns {batteries, payout (plan bonuses included), key}.

const CAP := 300.0
const NEEDS := [&"auto_test", &"auto_sort", &"auto_balance", &"auto_stand", &"auto_passports", &"auto_dispatch"]
const STEP := 0.5   ## Seconds per balancing step.

static func apply(state: GradeState, elapsed: float, rng: RandomNumberGenerator) -> Dictionary:
    var out := {"batteries": 0, "payout": 0.0, "key": "UI_OFFLINE_ASSEMBLY"}
    if elapsed <= 0.0 or NEEDS.any(func(s: StringName) -> bool: return not GradeRules.has(state, s)):
        return out
    var before := state.tokens
    var left := minf(elapsed, CAP)
    var slots := AssemblyRules.frame_slots(state)
    var per_cell := maxf(60.0 / maxf(GradeRules.inflow(state), 0.1), 0.5)
    var seen := GradeRules.has(state, &"defect_detection")
    while left > 0.0:
        var frame: Array = []
        while frame.size() < slots:
            var c := AssemblyRules.roll_cell(rng, state)
            left -= per_cell
            if not (seen and c.defect):
                frame.append(c)
        while AssemblyRules.stability(frame) < AssemblyRules.auto_target(state):
            AssemblyRules.apply_charges(frame, AssemblyRules.balance_step(frame, 0.6, STEP, state))
            left -= STEP
        left -= GradeRules.value(state, &"stand_time", 3.0) + GradeRules.value(state, &"dispatch_time", 1.5) + 3.0
        if left <= 0.0:
            break
        if rng.randf() < GradeRules.value(state, &"fault_chance", 0.05):
            if not GradeRules.has(state, &"patch_auto"):
                break
            left -= GradeRules.value(state, &"repair_time", 8.0)
        if not AssemblyRules.stand_passes(frame, state):
            continue
        state.tokens += AssemblyRules.payout(frame, state)
        Plans.on_hand_in(state, slots)
        state.dispatches += 1
        out.batteries += 1
    out.payout = state.tokens - before
    return out
