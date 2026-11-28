extends Node
## PATCH's reporting in the Hall (level-2-hall.md: "his useful work is the report").
## - Visor status lines: the jam notice, and with "diagnostics" the bottleneck now.
## - The shift report: every REPORT_SECONDS a PATCH line with flow, rejects and
##   downtime since the last one (HallTally), also logged ("goes upward").
## Machines feed it through the "hall_monitor" group (on_release, on_crate).

const REPORT_SECONDS := 180.0
const RETRY_SECONDS := 10.0
const NECKS := {&"jam": "UI_NECK_JAM", &"dispatch": "UI_NECK_DISPATCH", &"cleaning": "UI_NECK_CLEANING",
    &"inspection": "UI_NECK_INSPECTION", &"inflow": "UI_NECK_INFLOW", &"none": "UI_NECK_NONE"}

var tally := HallTally.new()
var _g: Node
var _report_t := 0.0

func setup(gameplay: Node) -> void:
    _g = gameplay
    add_to_group("hall_monitor")
    add_to_group("status_lines")

func on_release() -> void:
    tally.released += 1

func on_crate(report: Dictionary) -> void:
    tally.add_crate(report, report.payout)

## Lines for the visor status block (GradeFlow asks every few frames).
func status_lines() -> Array[String]:
    var out: Array[String] = []
    var belt := get_tree().get_first_node_in_group("belt")
    if belt.jammed and not belt.repairing:
        out.append(tr("UI_JAM_AUTO" if GradeRules.has(_g.shift, &"patch_auto") else "UI_JAM"))
    if GradeRules.has(_g.shift, &"diagnostics"):
        out.append(tr("UI_DIAG").format({"neck": tr(NECKS[HallRules.bottleneck(snapshot())])}))
    return out

func snapshot() -> Dictionary:
    var belt := get_tree().get_first_node_in_group("belt")
    var cleaner := get_tree().get_first_node_in_group("cleaner")
    var cap := HallRules.crate_capacity(_g.shift)
    var blocked: bool = not _g.shift.sealed.is_empty()
    for lane in HallRules.CRATE_LANES:
        blocked = blocked or _g.shift.crates.get(lane, []).size() >= cap
    return {"belt": belt.units.size(), "buffer": belt.buffer(), "jammed": belt.jammed,
        "cleaning": cleaner.queue.size() + int(cleaner.busy_cleaning), "crates_blocked": blocked}

func _process(delta: float) -> void:
    if _g == null or _g.flow.locked:
        return
    tally.seconds += delta
    if get_tree().get_first_node_in_group("belt").jammed:
        tally.downtime += delta
    _report_t += delta
    if _report_t < REPORT_SECONDS:
        return
    if tally.released == 0:
        _report_t = 0.0
    elif _g.flow.say("PATCH: " + tr("PATCH_REPORT").format(tally.summary(false))):
        _report_t = 0.0
        EventLog.log_event("shift_report", tally.summary())
        Sound.play(&"report")
    else:
        _report_t = REPORT_SECONDS - RETRY_SECONDS   # a beat is playing: try again shortly
