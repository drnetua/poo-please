class_name Shop
extends RefCounted
## Upgrade purchasing over a GradeDef's branches. A step is locked until the previous
## step in its branch is bought (glossary: Branch / Step). Kept free of autoloads:
## the owner connects to `purchased` to log and to react to the key upgrade (rule 10).

signal purchased(step: UpgradeDef)

var def: GradeDef
var state: GradeState

func _init(grade_def: GradeDef, grade_state: GradeState) -> void:
    def = grade_def
    state = grade_state

## The next unbought step of each open branch (the only one that branch can buy next;
## a branch may open or close on a story event). Until the gate step (the visor) is
## bought, it is the only thing on offer.
func available_steps() -> Array[UpgradeDef]:
    var out: Array[UpgradeDef] = []
    if def.gate_upgrade != null and not state.has(def.gate_upgrade):
        out.append(def.gate_upgrade)
        return out
    for branch in def.branches:
        if not branch.open_in(state):
            continue
        for step in branch.steps:
            if not state.has(step):
                out.append(step)
                break
    return out

func can_buy(step: UpgradeDef) -> bool:
    return step in available_steps() and state.can_buy(step)

func buy(step: UpgradeDef) -> bool:
    if not can_buy(step):
        return false
    state.buy(step)
    purchased.emit(step)
    return true
