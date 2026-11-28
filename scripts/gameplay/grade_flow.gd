extends Node
## The grade's director: one-time events show crayon prompts (before the visor)
## and visor lines (after), all keyed in GradeDef data; every purchase fires
## "bought_<id>". Issues plans with the visor, keeps the visor status lines (plan,
## estimate, QC, box monitor), saves the shift (every 30 s, on hand-in and purchase,
## on Esc), applies offline progress on resume (GradeDef.offline_model), adds the
## status lines of nodes in the "status_lines" group, and runs the key-upgrade ending
## (staged in the room by a "grade_ending" node when the grade has one).

signal line(id: StringName)   ## Each visor line of a beat as it shows (staged scenes follow it).

const DIALOGUE := preload("res://scripts/systems/dialogue.gd")
const LINE_SECONDS := 3.0   ## Auto-advance for visor lines during play.
const AUTOSAVE_SECONDS := 30.0
const STATUS_SECONDS := 0.25

var locked := false
var _g: Node
var _dialogue: Node
var _status_t := 0.0
var _save_t := 0.0

func setup(gameplay: Node) -> void:
    _g = gameplay
    _dialogue = DIALOGUE.new()
    _g.visor.add_child(_dialogue)
    _dialogue.line.connect(func(id: StringName) -> void: line.emit(id))
    _g.shop.purchased.connect(_on_purchased)
    EventLog.log_event("grade_start", {"grade": _g.shift.def.number})
    for name in _g.shift.seen:   # resumed shift: crayons already drawn stay drawn
        if _g.shift.def.crayons.has(name):
            _show_crayon(name, _g.shift.def.crayons[name])
    event("start")
    Sound.music(_g.shift.def.music)
    if Game.offline_seconds > 0.0:
        _offline(Game.offline_seconds)
        Game.offline_seconds = 0.0

## Fire a named moment once per shift (start, box_full, first_payout, bought_<id> ...).
func event(name: String) -> void:
    if _g.shift.seen.has(name):
        return
    _g.shift.seen[name] = true
    var def: GradeDef = _g.shift.def
    if def.crayons.has(name):
        _show_crayon(name, def.crayons[name])
        Sound.play(&"scratch")
    if def.beats.has(name) and name != "key_bought" and name != "confession":
        _dialogue.play(_beats(def.beats[name]), LINE_SECONDS)

func on_hand_in(report: Dictionary) -> void:
    EventLog.log_event("hand_in", report)
    _plans_done(Plans.on_hand_in(_g.shift, report.samples))
    if report.samples > 0:
        event("first_payout")
    Game.save()

## A Hall crate went out (Grade 02): log, fire "dispatch_<n>", count plan units, save.
func on_dispatch(report: Dictionary) -> void:
    EventLog.log_event("dispatch", report)
    _plans_done(Plans.on_hand_in(_g.shift, report.containers))
    event("dispatch_%d" % _g.shift.dispatches)
    Game.save()

## A completed plan: the grade's "plan_done" beat the first time (M2.4), else a line.
func _plans_done(done: Array[PlanDef]) -> void:
    for p in done:
        if _g.shift.def.beats.has("plan_done") and not _g.shift.seen.has("plan_done"):
            event("plan_done")
        else:
            _g.visor.show_message(tr("UI_PLAN_DONE").format({"plan": tr(p.title)}))

## A scene in the middle of play (Grade 05's confession): play stops, the grade's beat
## `name` plays click by click (each line goes out on `line`), then play resumes. Once
## per shift; seen from its start (a branch may open on it). Await it.
func stage(name: String) -> void:
    if _g.shift.seen.has(name):
        return
    _g.shift.seen[name] = true
    locked = true
    _dialogue.play(_beats(_g.shift.def.beats.get(name, PackedStringArray())))
    await _dialogue.finished
    locked = false
    Game.save()

## True while a beat is on the visor.
func talking() -> bool:
    return _dialogue.is_active()

## A line on the visor outside the scripted beats (PATCH's report); dropped while
## a beat is playing so it never cuts one off.
func say(text: String) -> bool:
    if _dialogue.is_active():
        return false
    _g.visor.show_message(text)
    return true

## The plan line for the visor and the CRT ("" before plans are issued).
func plan_text() -> String:
    var s: GradeState = _g.shift
    var p := Plans.next(s) if s.plans_issued else null
    if p == null:
        return ""
    return tr("UI_PLAN").format({"plan": tr(p.title), "units": s.plan_units, "target": Plans.units_for(s, p)})

func _process(delta: float) -> void:
    if _g == null or locked:
        return
    _save_t += delta
    if _save_t >= AUTOSAVE_SECONDS:
        _save_t = 0.0
        Game.save()
    _lean()
    _status_t += delta
    if _status_t >= STATUS_SECONDS and _g.shift.visor_on:
        _status_t = 0.0
        _update_status()

func _exit_tree() -> void:
    Sound.stop_music(0.4)

func _unhandled_input(event: InputEvent) -> void:
    if not locked and event.is_action_pressed("ui_cancel"):
        get_viewport().set_input_as_handled()
        Game.save()
        Game.go_menu()

## The store view leans in while there is something to read (always, at the CRT).
func _lean() -> void:
    var rig: Node = _g.rig
    if rig.current == GameEnums.Compass.W and not rig.busy and not rig.leaned and not _g.pointer.turning:
        rig.lean(true)

func _update_status() -> void:
    var s: GradeState = _g.shift
    var lines: Array[String] = []
    var plan := plan_text()
    if plan != "":
        lines.append(plan)
    if GradeRules.has(s, &"estimate") and not s.box.is_empty():
        lines.append(tr("UI_ESTIMATE").format({"payout": roundi(Economy.report(s.box, s.def.product.base_value).payout)}))
    if GradeRules.has(s, &"qc") and not s.box.is_empty():
        var r := Economy.report(s.box, s.def.product.base_value)
        var dirt := 0.0
        for p in s.box:
            dirt += p.contamination
        lines.append(tr("UI_QC").format({"quality": roundi(r.quality * 100.0), "clean": roundi((1.0 - dirt / s.box.size()) * 100.0)}))
    if GradeRules.has(s, &"arms") and s.arm_wind > 0.0:
        lines.append(tr("UI_ARM").format({"seconds": ceili(s.arm_wind)}))
    for n in get_tree().get_nodes_in_group("status_lines"):   # the grade's own machines
        lines.append_array(n.status_lines())
    _g.visor.show_status("\n".join(lines))
    _g.visor.show_box_monitor(GradeRules.has(s, &"box_monitor"), s.box.size(), GradeRules.box_capacity(s))

func _on_purchased(step: UpgradeDef) -> void:
    EventLog.log_event("purchase", {"id": step.id, "cost": step.cost})
    if step.cue != &"":
        Sound.play(step.cue)
    var tray := get_tree().get_first_node_in_group("tray")
    if tray != null and step.effects.any(func(e: StatEffect) -> bool: return e.stat == &"sand_tint"):
        tray.filler_pending = true
    if step == _g.shift.def.gate_upgrade:
        _g.shift.plans_issued = not _g.shift.def.plans.is_empty()
        await _g.visor.put_on()
        event("visor_on")
        event("plans")
    event("bought_" + String(step.id))
    if step.is_key:
        _end_grade()
    else:
        Game.save()

func _offline(seconds: float) -> void:
    var rng := RandomNumberGenerator.new()
    rng.randomize()
    var model: Script = _g.shift.def.offline_model if _g.shift.def.offline_model != null else OfflineShift
    var r: Dictionary = model.apply(_g.shift, seconds, rng)
    EventLog.log_event("offline", r)
    if r.get("pieces", r.get("containers", r.get("runs", r.get("batteries", 0)))) > 0:   # anything happened while away
        r.payout = roundi(r.payout)
        _g.visor.show_message(tr(r.get("key", "UI_OFFLINE")).format(r))

func _end_grade() -> void:
    locked = true
    _g.visor.show_status("")   # only the key lines from here on
    _g.visor.show_readings("")
    var ending := get_tree().get_first_node_in_group("grade_ending")   # the in-room ending, if any
    if ending == null or not ending.keeps_music:
        Sound.stop_music(2.5)   # the tune drags and cuts out (style-and-music.md)
    _g.shift.seen["key_bought"] = true
    var keys: PackedStringArray = _g.shift.def.beats.get("key_bought", PackedStringArray())
    if ending != null:
        _dialogue.line.connect(ending.on_line)
        _dialogue.finished.connect(func() -> void:
            await ending.finish()
            _after_key_lines(), CONNECT_ONE_SHOT)
        ending.begin()
    else:
        _dialogue.finished.connect(_after_key_lines, CONNECT_ONE_SHOT)
    _dialogue.play(_beats(keys))

func _after_key_lines() -> void:
    var def: GradeDef = _g.shift.def
    EventLog.log_event("grade_complete", {"grade": def.number})
    var after := Game.complete_grade()   # the next grade, or the menu
    if def.cutscene != null:
        Game.play_cutscene(def.cutscene, after, def.cutscenes_after(Game.profile))
    else:
        Game.go_to(after)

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
        b.speaker = GameEnums.Speaker.PATCH if k.begins_with("PATCH_") else GameEnums.Speaker.MANAGEMENT
        out.append(b)
    return out
