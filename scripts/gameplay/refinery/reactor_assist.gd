extends Node
## The reactor's helpers, bought over the grade (level-3-plant.md):
## - auto-loading (Intake): an idle reactor loads the next batch and starts the run;
## - recipes (Resonance): a loaded batch puts the dial near its spot (±RECIPE_ERROR);
## - auto-tuning (Resonance): the dial follows the drifting spot, off by auto_error —
##   a hand on the dial does better (the manual-action bonus) and overrides it;
## - visor lines: the coolant leak, the lab's class forecast, PATCH's overheat forecast;
## - PATCH's run report every REPORT_EVERY runs: where purity was lost and why.

const AUTO_START := 1.0
const RECIPE_ERROR := 0.05
const FOLLOW := 0.3          ## How far the tuner turns the dial per second.
const REPORT_EVERY := 4
const REPORT_DELAY := 4.0

var _g: Node
var _reactor: Node
var _start_t := 0.0
var _runs := 0

func setup(gameplay: Node) -> void:
    _g = gameplay
    add_to_group("status_lines")
    _reactor = get_tree().get_first_node_in_group("reactor")
    _reactor.batch_loaded.connect(_on_loaded)
    _reactor.run_finished.connect(_on_run)

func _process(delta: float) -> void:
    if _g == null or _g.flow.locked:
        return
    if GradeRules.has(_g.shift, &"auto_load") and not _reactor.running:
        if _reactor.batch == null:
            get_tree().get_first_node_in_group("hopper").load_reactor()
            _start_t = 0.0
        else:
            _start_t += delta
            if _start_t >= AUTO_START:
                _reactor.start()
    var dial := get_tree().get_first_node_in_group("resonance")
    if GradeRules.has(_g.shift, &"auto_tune") and _reactor.batch != null and not dial.dragging:
        var want := RefineryRules.auto_dial(_reactor.spot, _g.shift)
        dial.set_value(move_toward(dial.value, want, FOLLOW * delta))

func status_lines() -> Array[String]:
    var out: Array[String] = []
    var leak := get_tree().get_first_node_in_group("leak")
    if leak != null and leak.jammed and not leak.repairing:
        out.append(tr("UI_LEAK_AUTO" if GradeRules.has(_g.shift, &"patch_auto") else "UI_LEAK"))
    if not _reactor.running:
        return out
    var feed: float = get_tree().get_first_node_in_group("feed").value
    if GradeRules.has(_g.shift, &"forecast"):
        var r := RefineryRules.run_result(_reactor.batch, feed, _reactor.avg_match(), _reactor.heat, _g.shift, _reactor.process_id())
        out.append(tr("UI_FORECAST").format({"class": RefineryRules.CLASSES[RefineryRules.cell_class(r.purity, _g.shift)]}))
    if GradeRules.has(_g.shift, &"heat_forecast"):
        var s := RefineryRules.overheat_in(_reactor.heat, feed, _g.shift, _reactor.leaking())
        if s >= 0.0 and s < 20.0:
            out.append(tr("UI_OVERHEAT_IN").format({"seconds": ceili(s)}))
    return out

func _on_loaded(_piece: PieceState) -> void:
    if GradeRules.has(_g.shift, &"recipes") and not GradeRules.has(_g.shift, &"auto_tune"):
        var dial := get_tree().get_first_node_in_group("resonance")
        dial.set_value(_reactor.spot + randf_range(-RECIPE_ERROR, RECIPE_ERROR))

func _on_run(_result: Dictionary, feed: float, avg: float, piece: PieceState) -> void:
    _runs += 1
    if _runs % REPORT_EVERY != 0:
        return
    var lost := RefineryRules.losses(piece, feed, avg)
    get_tree().create_timer(REPORT_DELAY).timeout.connect(func() -> void:
        if _g.flow.say("PATCH: " + tr("PATCH_RUN_REPORT").format(lost)):
            EventLog.log_event("run_report", lost))
