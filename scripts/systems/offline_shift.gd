class_name OfflineShift
extends RefCounted
## Offline progress for a resumed shift (glossary rule 19: minimal). Only the wound
## robotic arm works: it runs for min(elapsed, remaining wind), moving one piece per
## arm_interval (bounded by the tray's inflow) into the box. With auto-unload a
## full box is handed in (Economy + Plans, same as online); without it, a full box
## stops the arm. Returns {pieces, handins, payout}.

static func apply(state: GradeState, elapsed: float, rng: RandomNumberGenerator) -> Dictionary:
    var out := {"pieces": 0, "handins": 0, "payout": 0.0}
    if not GradeRules.has(state, &"arms") or elapsed <= 0.0 or state.arm_wind <= 0.0:
        return out
    var run := minf(elapsed, state.arm_wind)
    state.arm_wind -= run
    var by_arm := int(run / GradeRules.arm_interval(state))
    var by_flow := int(run * GradeRules.inflow(state) / 60.0) + GradeRules.tray_capacity(state)
    for i in mini(by_arm, by_flow):
        if state.box.size() >= GradeRules.box_capacity(state):
            if not GradeRules.has(state, &"auto_unload"):
                break
            var r := Economy.hand_in_box(state)
            Plans.on_hand_in(state, r.samples)
            out.handins += 1
            out.payout += r.payout
        state.box.append(PieceState.roll(rng, GradeRules.quality_mean(state), GradeRules.start_contamination(state)))
        out.pieces += 1
    return out
