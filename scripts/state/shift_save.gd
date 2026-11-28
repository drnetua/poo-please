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
## Assembly Works: cells packed as [charge, cls, defect, tested, checked] (GradeState.pack_cells).
@export var cells: PackedFloat32Array = PackedFloat32Array()    ## On the rack (a held cell goes back here).
@export var frame: PackedFloat32Array = PackedFloat32Array()    ## Slots in line order; charge -1 = empty.
@export var tester: PackedFloat32Array = PackedFloat32Array()   ## The cell on the tester, if any.
## Planet: batteries at the Works, lit board links, shipments under way (PlanetRules dicts).
@export var waiting: int = 0
@export var links_on: Array[String] = []
@export var shipments: Array[Dictionary] = []
@export var disruptions: Array[Dictionary] = []   ## Planet: PlanetNetwork disruption dicts.
@export var delivered: int = 0
