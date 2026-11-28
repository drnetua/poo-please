class_name PlanDef
extends Resource
## One plan line (level-1-room.md: standard / extra / overtime). Counts only
## handed-in units; the bonus is paid at the hand-in that crosses it.

@export var title: String = ""   ## tr() key.
@export var units: int = 0
@export var bonus: float = 0.0
