extends Node3D
## The reactor (room N, level-3-plant.md). A sampled batch sits in the tray; its
## crystals "sing" at a sweet spot the feedstock sets (RefineryRules.sweet_spot). The
## hum's pitch and the crystal's glow rise as the resonance dial nears it — the skill.
## The trigger starts a run: the spot drifts slowly (small corrections pay), feed sets
## speed against purity and heat, the coolant lever vents heat, overheating throttles
## (nothing is destroyed); a coolant leak stops the loop cooling. The process switch
## (balanced / fast / precision) sets time against purity. With "second_line" a second
## crate runs alongside on the same heat, tuned automatically. At the end each line's
## cartridge goes to E, a poor run's residue goes back to the hopper, and the M3.2 run
## summary shows. Children: "Crystal" (mesh), "HeatBar" (mesh scaled by heat),
## "Sample" (the batch in the tray).

signal run_finished(result: Dictionary, feed: float, avg_match: float, piece: PieceState)
signal batch_loaded(piece: PieceState)

const FIRST_CARTRIDGE_DELAY := 4.0   ## Let the run summary be read before PATCH speaks.

var batch: PieceState
var batch2: PieceState   ## The second line's crate during a run.
var running := false
var heat := 0.0
var spot := 0.5
var _g: Node
var _t := 0.0
var _dur := 1.0
var _match_t := 0.0
var _weight := 0.0
var _peak := 0.0
var _proc_id := &"balanced"
var _drift_dir := 1.0
var _glow := StandardMaterial3D.new()

func setup(gameplay: Node) -> void:
    _g = gameplay
    add_to_group("reactor")
    add_to_group("status_lines")
    _glow.albedo_color = Color(0.55, 0.9, 0.85)
    _glow.emission_enabled = true
    _glow.emission = Color(0.4, 1.0, 0.9)
    $Crystal.material_override = _glow
    _show_crystal(0.0, 0.0)

## A sample in the tray: its readings on the visor; with "analysis" the lab adds an
## estimate of the sweet spot, off by up to ±lab_error.
func load_batch(piece: PieceState) -> void:
    batch = piece
    spot = RefineryRules.sweet_spot(piece)
    var text := tr("UI_SAMPLE").format({"mass": snappedf(piece.volume, 0.01),
        "potential": roundi(piece.quality * 100.0), "contamination": roundi(piece.contamination * 100.0)})
    if GradeRules.has(_g.shift, &"analysis"):
        var err := GradeRules.value(_g.shift, &"lab_error", 0.08)
        text += tr("UI_ANALYSIS").format({"spot": roundi(clampf(spot + randf_range(-err, err), 0.0, 1.0) * 100.0)})
    _g.visor.show_readings(text)
    batch_loaded.emit(piece)

## The run's average match so far (the forecast reads it).
func avg_match() -> float:
    return _match_t / maxf(_weight, 0.001)

func process_id() -> StringName:
    return _proc_id

func run_progress() -> float:
    return _t / _dur if running else 0.0

## The trigger: start a run (false when there is no batch or one is running).
func start() -> bool:
    if batch == null or running or _g.flow.locked:
        return false
    running = true
    _t = 0.0
    _match_t = 0.0
    _weight = 0.0
    _peak = heat
    var sw := get_tree().get_first_node_in_group("process")
    _proc_id = sw.process if sw != null else &"balanced"
    _dur = RefineryRules.run_seconds(_dial(&"feed"), _g.shift, _proc_id)
    _drift_dir = 1.0 if randf() < 0.5 else -1.0
    if GradeRules.has(_g.shift, &"second_line"):
        batch2 = get_tree().get_first_node_in_group("hopper").take()
    get_tree().call_group("leak", "maybe_leak")
    Sound.play(&"lever")
    return true

## The coolant lever: vent heat.
func vent() -> void:
    heat = maxf(0.0, heat - GradeRules.value(_g.shift, &"vent", 0.3))

func match_now() -> float:
    return RefineryRules.tune_match(_dial(&"resonance"), spot, _g.shift) if batch != null else 0.0

func status_lines() -> Array[String]:
    var out: Array[String] = []
    if running:
        out.append(tr("UI_RUN").format({"progress": roundi(_t / _dur * 100.0)}))
    if running or heat > 0.01:
        out.append(tr("UI_HEAT").format({"heat": roundi(heat * 100.0)}))
    return out

func _process(delta: float) -> void:
    if _g == null:
        return
    var m := match_now()
    Sound.hum(batch != null and not _g.flow.locked, 0.6 + 0.9 * m)
    if _g.flow.locked:
        return   # the key upgrade has taken over: the machines stand still
    if running:
        var feed := _dial(&"feed")
        var rate := RefineryRules.throttle(heat)
        heat = RefineryRules.heat_step(heat, feed, delta, _g.shift, leaking())
        _peak = maxf(_peak, heat)
        spot = clampf(spot + _drift_dir * GradeRules.value(_g.shift, &"drift", 0.01) * delta, 0.15, 0.85)
        _t += delta * rate
        _match_t += m * delta * rate
        _weight += delta * rate
        if _t >= _dur:
            _finish(feed)
    elif not leaking():
        heat = maxf(0.0, heat - GradeRules.value(_g.shift, &"cooling", 0.05) * delta)
    $HeatBar.scale.y = maxf(0.02, minf(heat, 1.2))
    $Sample.visible = batch != null
    _show_crystal(_t / _dur if running else 0.35 * float(batch != null), m)

func _finish(feed: float) -> void:
    var avg := _match_t / maxf(_weight, 0.001)
    var piece := batch
    var r := RefineryRules.run_result(batch, feed, avg, _peak, _g.shift, _proc_id)
    _output(batch, r)
    if batch2 != null:   # the second line ran on the automatic tuner's setting
        var spot2 := RefineryRules.sweet_spot(batch2)
        var m2 := RefineryRules.tune_match(RefineryRules.auto_dial(spot2, _g.shift), spot2, _g.shift)
        _output(batch2, RefineryRules.run_result(batch2, feed, m2, _peak, _g.shift, _proc_id))
    running = false
    batch = null
    batch2 = null
    Sound.play(&"crystal")
    EventLog.log_event("run", r)
    var summary := tr("MGMT_3_2").format({"recovered": roundi(r.recovered * 100.0), "purity": roundi(r.purity * 100.0),
        "heat": tr("UI_HEAT_" + r.heat), "unrecovered": roundi(r.unrecovered * 100.0)})
    _g.visor.show_readings("" if _g.flow.say(summary) else summary)   # a beat is playing: keep it in view
    if not _g.shift.seen.has("first_cartridge"):
        get_tree().create_timer(FIRST_CARTRIDGE_DELAY).timeout.connect(_g.flow.event.bind("first_cartridge"))
    run_finished.emit(r, feed, avg, piece)
    Game.save()

## A run's output: a cartridge for E, and residue back to the hopper after a poor run.
func _output(piece: PieceState, r: Dictionary) -> void:
    _g.shift.cartridges.append({"seed": r.seed, "purity": r.purity})
    var res := RefineryRules.residue(piece, r, _g.shift)
    if res != null:
        _g.shift.box.append(res)   # the hopper reprocesses residue first

func leaking() -> bool:
    var leak := get_tree().get_first_node_in_group("leak")
    return leak != null and leak.jammed

func _show_crystal(growth: float, glow: float) -> void:
    $Crystal.scale = Vector3.ONE * lerpf(0.05, 1.0, clampf(growth, 0.0, 1.0))
    _glow.emission_energy_multiplier = 0.2 + 2.5 * glow

func _dial(group: StringName) -> float:
    var d := get_tree().get_first_node_in_group(group)
    return d.value if d != null else 0.5

func _exit_tree() -> void:
    Sound.hum(false)
