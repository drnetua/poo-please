class_name UpgradeDef
extends Resource
## One purchasable step in the shop (glossary: Step / Key upgrade).

@export var id: StringName = &""
@export var title: String = ""
@export var cost: float = 0.0
@export_multiline var description: String = ""
@export var is_key: bool = false  ## The key upgrade ends the grade.
