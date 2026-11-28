class_name BranchDef
extends Resource
## An upgrade branch: ordered steps, each locked until the previous is bought.

@export var title: String = ""
@export var steps: Array[UpgradeDef] = []
