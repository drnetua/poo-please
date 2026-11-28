class_name GradeRules
extends RefCounted
## Effective stats of the current shift: the base value from data, changed by every
## bought step with that stat, branch by branch in step order (UpgradeDef.Mode).
## Pure and autoload-free so it unit-tests headlessly.

static func stat(state: GradeState, name: StringName, base: float) -> float:
    var v := base
    if state == null or state.def == null:
        return v
    for branch in state.def.branches:
        for step in branch.steps:
            if step.stat != name or not state.has(step):
                continue
            match step.mode:
                UpgradeDef.Mode.SET: v = step.value
                UpgradeDef.Mode.ADD: v += step.value
                UpgradeDef.Mode.MUL: v *= step.value
    return v

static func box_capacity(state: GradeState) -> int:
    return int(stat(state, &"box_capacity", state.def.box_capacity))

## Pieces per minute.
static func inflow(state: GradeState) -> float:
    return stat(state, &"inflow", state.def.source.inflow)

static func quality_mean(state: GradeState) -> float:
    return clampf(stat(state, &"quality", state.def.source.quality), 0.0, 1.0)

static func start_contamination(state: GradeState) -> float:
    return clampf(stat(state, &"contamination", state.def.source.contamination), 0.0, 1.0)

## Multiplier on how fast shaking cleans.
static func clean_rate(state: GradeState) -> float:
    return stat(state, &"clean_rate", 1.0)
