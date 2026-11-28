class_name UpgradeDef
extends Resource
## One purchasable step in the shop (glossary: Step / Key upgrade). Its effect is one
## stat change, applied by GradeRules in branch order; all numbers live in data.

enum Mode { SET, ADD, MUL }

@export var id: StringName = &""
@export var title: String = ""          ## tr() key (UPG_*).
@export var cost: float = 0.0
@export_multiline var description: String = ""   ## tr() key (UPG_*_DESC).
@export var is_key: bool = false  ## The key upgrade ends the grade.
@export var stat: StringName = &""      ## Which GradeRules stat it changes ("" = none).
@export var value: float = 0.0
@export var mode: Mode = Mode.SET
