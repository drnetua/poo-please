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
@export var secret_cutscene: CutsceneDef  ## Follows `cutscene` when all three secret pieces were found.
## Visor lines per event: event StringName -> PackedStringArray of tr() keys.
@export var beats: Dictionary = {}
## Crayon wall prompts per event: event StringName -> tr() key.
@export var crayons: Dictionary = {}
@export var tray_capacity: int = 12       ## Pieces lying in the tray, at most.
@export var plans: Array[PlanDef] = []    ## One round; each next round is scaled by plan_growth.
@export var plan_growth: float = 2.0
@export var arm_interval: float = 6.0     ## Seconds per piece the wound arm moves.
@export var arm_wind_step: float = 30.0   ## Seconds of running added per click.
@export var arm_wind_max: float = 300.0
@export var sand_colors: PackedColorArray = PackedColorArray()   ## Indexed by the sand_tint stat.
@export var music: StringName = &""       ## Sound cue looped while the grade is open.
## Base values of grade-specific stats (stat name -> number); see GradeRules.value().
@export var base_stats: Dictionary = {}
## Offline progress rule: a script with static apply(state, elapsed, rng) -> Dictionary
## (OfflineShift when unset). The result's "key" names its visor report line.
@export var offline_model: Script

## The cutscenes that follow `cutscene` after the key upgrade: the secret shot once
## all three secret pieces were found (side-lines.md).
func cutscenes_after(profile: ProfileState) -> Array[CutsceneDef]:
    var out: Array[CutsceneDef] = []
    if secret_cutscene != null and profile != null and profile.secret_complete():
        out.append(secret_cutscene)
    return out
