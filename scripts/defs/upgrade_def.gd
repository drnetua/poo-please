class_name UpgradeDef
extends Resource
## One purchasable step in the shop (glossary: Step / Key upgrade). Its effects are
## stat changes, applied by GradeRules in branch order; all numbers live in data.

@export var id: StringName = &""
@export var title: String = ""          ## tr() key (UPG_*).
@export var cost: float = 0.0
@export_multiline var description: String = ""   ## tr() key (UPG_*_DESC).
@export var is_key: bool = false  ## The key upgrade ends the grade.
@export var effects: Array[StatEffect] = []
