class_name Plans
extends RefCounted
## Plans (level-1-room.md, M1.6): standard / extra / overtime targets in handed-in
## units. Each line's bonus is paid once, at the hand-in that crosses it (tokens
## are paid only at hand-in). After the last line a new round starts, scaled by
## GradeDef.plan_growth. Pure and autoload-free.

## Target units, scaled by the round and by "quota" steps (M2.3: +25%).
static func units_for(state: GradeState, plan: PlanDef) -> int:
    return int(round(plan.units * pow(state.def.plan_growth, state.plan_round) * GradeRules.stat(state, &"quota", 1.0)))

static func bonus_for(state: GradeState, plan: PlanDef) -> float:
    return plan.bonus * pow(state.def.plan_growth, state.plan_round) * GradeRules.plan_bonus(state)

## The next uncompleted plan line this round, or null.
static func next(state: GradeState) -> PlanDef:
    for p in state.def.plans:
        if state.plan_units < units_for(state, p):
            return p
    return null

## Count handed-in units; pay bonuses crossed; return the plans completed.
static func on_hand_in(state: GradeState, units: int) -> Array[PlanDef]:
    var done: Array[PlanDef] = []
    if not state.plans_issued or state.def.plans.is_empty() or units <= 0:
        return done
    var before := state.plan_units
    state.plan_units += units
    for p in state.def.plans:
        var target := units_for(state, p)
        if before < target and state.plan_units >= target:
            state.tokens += bonus_for(state, p)
            done.append(p)
    if state.plan_units >= units_for(state, state.def.plans[-1]):
        state.plan_round += 1
        state.plan_units = 0
    return done
