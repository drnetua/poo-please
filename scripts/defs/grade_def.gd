class_name GradeDef
extends Resource
## Static definition of one Grade (01-05). Data, not a scene:
## the single Gameplay scene renders any GradeDef.

const PATH := "res://data/grades/grade_%02d.tres"   ## % grade number (1-5).

@export_range(1, 5) var number: int = 1
@export var place: String = ""   ## Habitat, Hall, Refinery, Assembly Works, Planet.
@export var rank: String = ""    ## The player's rank for this grade.
@export var scale: float = 1.0   ## Order of magnitude; grows each grade.
@export var product: ProductDef
@export var source: SourceDef
@export var rooms: Array[RoomDef] = []
@export var branches: Array[BranchDef] = []
@export var key_upgrade: UpgradeDef
@export var classification: String = ""  ## What the system names the player.
@export var blockout_scene: PackedScene   ## Greybox visuals; swapped for models later.
@export var gate_upgrade: UpgradeDef      ## The only catalog item until bought (the visor).
@export var box_capacity: int = 5         ## Base box size; Box steps change it.
@export var handin_seconds: float = 2.0   ## How long the machine is busy after the lever.
@export var cutscene: CutsceneDef         ## Plays after the key upgrade.
## Visor lines per event: event StringName -> PackedStringArray of tr() keys.
@export var beats: Dictionary = {}
## Crayon wall prompts per event: event StringName -> tr() key.
@export var crayons: Dictionary = {}
