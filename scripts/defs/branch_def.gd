class_name BranchDef
extends Resource
## An upgrade branch: ordered steps, each locked until the previous is bought.

@export var title: String = ""
@export var steps: Array[UpgradeDef] = []
@export var opens_on: String = ""    ## Hidden until this one-time event was seen (GradeState.seen).
@export var closes_on: String = ""   ## Gone from the catalog once this event was seen.

func open_in(state: GradeState) -> bool:
    return (opens_on == "" or state.seen.has(opens_on)) and (closes_on == "" or not state.seen.has(closes_on))
