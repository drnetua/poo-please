extends Node
## Debug overlay + cheats. Autoload "Debug". The panel is added to the root so it
## survives scene changes; toggled with the debug_toggle action (gated by a flag).

const PANEL := preload("res://ui/debug/DebugPanel.tscn")

var _panel: CanvasLayer

func _ready() -> void:
    _panel = PANEL.instantiate()
    _panel.visible = false
    get_tree().root.add_child.call_deferred(_panel)

func _input(event: InputEvent) -> void:
    if event.is_action_pressed("debug_toggle") and Settings.flags.get("debug_enabled", false):
        _panel.visible = not _panel.visible

func give_tokens(amount: float) -> void:
    if Game.shift != null:
        Game.shift.tokens += amount

## Debug runs use a fresh profile and no slot (slot_index -1), so Game.save()
## is a no-op and a jump can never overwrite a player's save.
func jump_to_grade(n: int) -> void:
    Game.slot_index = -1
    Game.profile = ProfileState.new()
    Game.start_grade_number(n)

func play_cutscene_number(n: int, back: String = Game.MAIN_MENU) -> void:
    var def: CutsceneDef = load(CutsceneDef.PATH % n)
    if def != null:
        Game.play_cutscene(def, back)

func set_time_scale(s: float) -> void:
    Clock.time_scale = s

func reset_save() -> void:
    for i in SaveSystem.COUNT:
        SaveSystem.wipe(i)
