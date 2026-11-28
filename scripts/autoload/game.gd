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
var cutscene_queue: Array[CutsceneDef] = []   ## Cutscenes still to play before `cutscene_back`.
var offline_seconds := 0.0   ## Time away for a resumed shift; Gameplay consumes it.
var pending_placeholder_title: String   ## tr() key read by the Placeholder scene on load.
var placeholder_back: String = MAIN_MENU   ## Scene the Placeholder's Back returns to.

func _ready() -> void:
    profile = ProfileState.new()

## Closing the window mid-shift keeps the shift (resumed by Continue).
func _notification(what: int) -> void:
    if what == NOTIFICATION_WM_CLOSE_REQUEST and in_gameplay():
        save()

func in_gameplay() -> bool:
    var scene := get_tree().current_scene
    return shift != null and scene != null and scene.scene_file_path == GAMEPLAY

## Start a brand-new profile in a slot and open the first grade. Saves at once so
## the slot shows as occupied (overwriting any old save there) and Continue works.
func new_game(slot: int) -> void:
    slot_index = slot
    profile = ProfileState.new()
    start_grade_number(1)
    save()

## Load a saved slot and resume its grade: mid-shift when the slot holds one (the
## time away is handed to Gameplay as offline_seconds), else from the start.
func continue_slot(slot: int) -> void:
    var s := SaveSystem.load_slot(slot)
    if s == null:
        return
    slot_index = slot
    profile = s.profile
    var def: GradeDef = load(GradeDef.PATH % s.last_grade)
    if def != null and s.shift != null and s.shift.grade == def.number:
        offline_seconds = Clock.offline_seconds(s.saved_at)
        _open_grade(GradeState.from_save(def, s.shift))
    else:
        start_grade_number(s.last_grade)

func start_grade_number(n: int) -> void:
    var def: GradeDef = load(GradeDef.PATH % n)
    if def == null:
        push_warning("No grade data for grade %d" % n)
        return
    start_grade(def)

## Begin a grade from zero (glossary rule 1) and open the Gameplay scene.
func start_grade(def: GradeDef) -> void:
    offline_seconds = 0.0
    _open_grade(GradeState.new(def))

func _open_grade(state: GradeState) -> void:
    shift = state
    grade_started.emit(state.def)
    get_tree().change_scene_to_file(GAMEPLAY)

## Called when the key upgrade's lines end (glossary rule 10). The next grade, when
## its data exists, opens as a fresh shift (saved, so Continue lands there); returns
## the scene to go to after the cutscene: Gameplay for the next grade, else the menu.
func complete_grade() -> String:
    if shift == null:
        return MAIN_MENU
    var def := shift.def
    profile.grades_completed = maxi(profile.grades_completed, def.number)
    var next_path := GradeDef.PATH % (def.number + 1)
    var next: GradeDef = load(next_path) if ResourceLoader.exists(next_path) else null
    shift = GradeState.new(next) if next != null else null
    offline_seconds = 0.0
    save(def.number)
    grade_completed.emit(def)
    return GAMEPLAY if next != null else MAIN_MENU

## Play a cutscene; when it ends (or is skipped) the next one in `then` plays, and
## after the last the game goes to `back`.
func play_cutscene(def: CutsceneDef, back: String = MAIN_MENU, then: Array[CutsceneDef] = []) -> void:
    pending_cutscene = def
    cutscene_back = back
    cutscene_queue = then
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

## Write the slot: the profile, plus the shift in progress (resumable). Debug runs
## (slot_index -1) never save. `grade` names the grade when no shift is open.
func save(grade: int = 0) -> void:
    if slot_index < 0:
        return
    var slot := SaveSlot.new()
    slot.slot_index = slot_index
    slot.profile = profile
    if shift != null:
        slot.last_grade = shift.def.number
        slot.shift = shift.to_save()
    else:
        slot.last_grade = maxi(grade, 1)
    SaveSystem.save_slot(slot)
