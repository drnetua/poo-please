extends Node
## Central runtime hub, registered as the "Game" autoload.
## Holds the permanent profile and the current shift, and owns scene switching.

signal grade_started(def: GradeDef)
signal grade_completed(def: GradeDef)

const MAIN_MENU := "res://scenes/MainMenu.tscn"
const GAMEPLAY := "res://scenes/Gameplay.tscn"
const CUTSCENE := "res://scenes/Cutscene.tscn"
const PLACEHOLDER := "res://scenes/menu/Placeholder.tscn"
const OPTIONS := "res://scenes/menu/Options.tscn"
const DISPLAY := "res://scenes/menu/Display.tscn"
const SLOT_SELECT := "res://scenes/menu/SlotSelect.tscn"
const AUDIO := "res://scenes/menu/Audio.tscn"
const FLAGS := "res://scenes/menu/Flags.tscn"
const CREDITS := "res://scenes/menu/Credits.tscn"
const DEBUG_MENU := "res://scenes/menu/DebugMenu.tscn"

var profile: ProfileState
var shift: GradeState
var slot_index: int = -1
var pending_cutscene: CutsceneDef   ## Read by the Cutscene scene on load.
var cutscene_back: String = MAIN_MENU   ## Scene the Cutscene returns to when done.
var pending_placeholder_title: String   ## tr() key read by the Placeholder scene on load.
var placeholder_back: String = MAIN_MENU   ## Scene the Placeholder's Back returns to.

func _ready() -> void:
    profile = ProfileState.new()

## Start a brand-new profile in a slot and open the first grade. Saves at once so
## the slot shows as occupied (overwriting any old save there) and Continue works.
func new_game(slot: int) -> void:
    slot_index = slot
    profile = ProfileState.new()
    start_grade_number(1)
    save()

## Load a saved slot and resume its grade.
func continue_slot(slot: int) -> void:
    var s := SaveSystem.load_slot(slot)
    if s == null:
        return
    slot_index = slot
    profile = s.profile
    start_grade_number(s.last_grade)

func start_grade_number(n: int) -> void:
    var def: GradeDef = load(GradeDef.PATH % n)
    if def == null:
        push_warning("No grade data for grade %d" % n)
        return
    start_grade(def)

## Begin a grade from zero (glossary rule 1) and open the Gameplay scene.
func start_grade(def: GradeDef) -> void:
    shift = GradeState.new(def)
    grade_started.emit(def)
    get_tree().change_scene_to_file(GAMEPLAY)

## Called by the shop when the key upgrade is bought (glossary rule 10).
func complete_grade() -> void:
    if shift == null:
        return
    var def := shift.def
    profile.grades_completed = maxi(profile.grades_completed, def.number)
    save()
    grade_completed.emit(def)

## Play a cutscene; when it ends (or is skipped) the game goes to `back`.
func play_cutscene(def: CutsceneDef, back: String = MAIN_MENU) -> void:
    pending_cutscene = def
    cutscene_back = back
    get_tree().change_scene_to_file(CUTSCENE)

func go_menu() -> void:
    go_to(MAIN_MENU)

func go_to(scene_path: String) -> void:
    get_tree().change_scene_to_file(scene_path)

## Open the shared "coming soon" placeholder with the given tr() key as its title;
## its Back returns to `back`. Later milestones replace these routes with real screens.
func go_placeholder(title_key: String, back: String = MAIN_MENU) -> void:
    pending_placeholder_title = title_key
    placeholder_back = back
    go_to(PLACEHOLDER)

func save() -> void:
    if slot_index < 0:
        return
    var slot := SaveSlot.new()
    slot.slot_index = slot_index
    slot.profile = profile
    slot.last_grade = shift.def.number if shift != null else 1
    SaveSystem.save_slot(slot)
