extends Node
## The grade's director: first-time events show crayon prompts (before the visor)
## and visor lines (after), all keyed in GradeDef data. Reacts to purchases: the gate
## step turns the visor on; the key upgrade locks input, plays its lines, completes
## the grade and starts the cutscene (glossary rule 10).

const DIALOGUE := preload("res://scripts/systems/dialogue.gd")
const LINE_SECONDS := 3.0   ## Auto-advance for visor lines during play.

var locked := false
var _g: Node
var _seen := {}
var _dialogue: Node

func setup(gameplay: Node) -> void:
    _g = gameplay
    _dialogue = DIALOGUE.new()
    _g.visor.add_child(_dialogue)
    _g.shop.purchased.connect(_on_purchased)
    EventLog.log_event("grade_start", {"grade": _g.shift.def.number})
    event("start")

## Fire a named moment once per shift (start, box_full, first_payout, ...).
func event(name: String) -> void:
    if _seen.has(name):
        return
    _seen[name] = true
    var def: GradeDef = _g.shift.def
    if def.crayons.has(name):
        _show_crayon(name, def.crayons[name])
    if def.beats.has(name) and name != "key_bought":
        _dialogue.play(_beats(def.beats[name]), LINE_SECONDS)

func on_hand_in(report: Dictionary) -> void:
    EventLog.log_event("hand_in", report)
    if report.samples > 0:
        event("first_payout")

func _on_purchased(step: UpgradeDef) -> void:
    EventLog.log_event("purchase", {"id": step.id, "cost": step.cost})
    if step == _g.shift.def.gate_upgrade:
        _g.visor.set_hud_visible(true)
        event("visor_on")
    if step.is_key:
        _end_grade()

func _end_grade() -> void:
    locked = true
    _seen["key_bought"] = true
    var keys: PackedStringArray = _g.shift.def.beats.get("key_bought", PackedStringArray())
    _dialogue.finished.connect(_after_key_lines, CONNECT_ONE_SHOT)
    _dialogue.play(_beats(keys))

func _after_key_lines() -> void:
    var def: GradeDef = _g.shift.def
    EventLog.log_event("grade_complete", {"grade": def.number})
    Game.complete_grade()
    if def.cutscene != null:
        Game.play_cutscene(def.cutscene, Game.MAIN_MENU)
    else:
        Game.go_menu()

## Crayon prompts are Label3D nodes named "Crayon_<event>" in the blockout.
func _show_crayon(name: String, key: String) -> void:
    for n in get_tree().get_nodes_in_group("crayons"):
        if n.name == "Crayon_" + name:
            n.text = key   # Label3D auto-translates its text
            n.visible = true

func _beats(keys: PackedStringArray) -> Array:
    var out := []
    for k in keys:
        var b := BeatDef.new()
        b.id = StringName(k)
        b.speaker = GameEnums.Speaker.MANAGEMENT
        out.append(b)
    return out
