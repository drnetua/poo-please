class_name ShiftSave
extends Resource
## The saved form of a GradeState, kept inside a SaveSlot so a grade can be resumed
## mid-shift (GradeState.to_save / from_save). Box pieces are packed as
## [quality, contamination, volume] triplets.

@export var grade: int = 1
@export var tokens: float = 0.0
@export var bought: Array[StringName] = []
@export var box: PackedFloat32Array = PackedFloat32Array()
@export var plan_round: int = 0
@export var plan_units: int = 0
@export var plans_issued: bool = false
@export var arm_wind: float = 0.0
@export var seen: Array[String] = []   ## One-time events already fired.
@export var crates: Dictionary = {}    ## Hall: lane -> packed triplets, like `box`.
@export var sealed: Array[String] = [] ## Hall: lanes whose crate is sealed.
@export var dispatches: int = 0
@export var rack: PackedInt32Array = PackedInt32Array()          ## Refinery: cell classes.
@export var cartridges: PackedFloat32Array = PackedFloat32Array() ## Refinery: [seed, purity] pairs.
@export var hopper: int = 0                                      ## Refinery: crates waiting.
