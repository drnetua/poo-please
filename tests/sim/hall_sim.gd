extends SceneTree
## Headless balance sim for the Hall (Grade 02), one step per second. A modelled player:
## - by hand: one container per CYCLE + scan_time (exact scan, right lane); good but
##   dirty containers go to Cleaning and come back after clean_time;
## - powered diverter: the machine releases every release_time, the player still
##   scans and throws the lever (CYCLE/2 + scan);
## - classification: the line runs by itself on (noisy) automatic readings;
## - jams (jam_chance per release): cleared by hand (HAND_CLEAR s) while the player is
##   at the belt, or by PATCH (repair_time) once he goes by himself;
## - full crates: sealed and dispatched on a trip to E (TRIP) unless auto-seal +
##   auto-dispatch; plans pay their bonuses; the cheapest affordable step is bought.
## Prints the minute of each purchase. Run: godot --headless -s res://tests/sim/hall_sim.gd

const CYCLE := 2.0       ## Seconds per container besides the scan (diverter + release).
const TRIP := 3.0        ## Seconds to turn to another room and back.
const HAND_CLEAR := 4.0  ## Seconds of clicking to free a jam by hand.

var s: GradeState
var rng := RandomNumberGenerator.new()

func _init() -> void:
    var def: GradeDef = load(GradeDef.PATH % 2)
    s = GradeState.new(def)
    var shop := Shop.new(def, s)
    rng.seed = 2
    for lane in HallRules.CRATE_LANES:
        var empty: Array[PieceState] = []
        s.crates[lane] = empty
    var t := 0.0
    var due := 0.0
    var queue: Array[PieceState] = []
    var cleaning: Array = []   ## [ready_time, piece]
    var work := 0.0
    var jam_left := 0.0
    var bought := 0
    print("grade 2 (Hall)")
    while not s.has(def.key_upgrade) and t < 3.0 * 3600.0:
        t += 1.0
        due += HallRules.inflow(s) / 60.0
        while due >= 1.0:
            due -= 1.0
            if queue.size() < int(GradeRules.value(s, &"belt_buffer", 7.0)):
                queue.append(_roll())
        for c in cleaning.duplicate():
            if c[0] <= t:
                cleaning.erase(c)
                queue.push_front(c[1])
        if jam_left > 0.0:
            jam_left -= 1.0
            continue
        work += 1.0
        if work >= _per_container() and not queue.is_empty():
            work = 0.0
            var p: PieceState = queue.pop_front()
            var lane := _lane(p)
            if lane == HallRules.CLEANING:
                HallRules.clean(p, s)
                var busy_until: float = cleaning[-1][0] if not cleaning.is_empty() else t
                cleaning.append([maxf(t, busy_until) + GradeRules.value(s, &"clean_time", 4.0), p])
            else:
                s.crates[lane].append(p)
            if rng.randf() < GradeRules.value(s, &"jam_chance", 0.04):
                jam_left = GradeRules.value(s, &"repair_time", 8.0) if GradeRules.has(s, &"patch_auto") else HAND_CLEAR
        for lane in HallRules.CRATE_LANES:
            if s.crates[lane].size() >= HallRules.crate_capacity(s):
                var r := HallRules.crate_report(s.crates[lane], lane, s)
                var auto := GradeRules.has(s, &"auto_seal") and GradeRules.has(s, &"auto_dispatch")
                s.tokens += HallRules.dispatch_payout(r.payout, not auto, s)
                Plans.on_hand_in(s, r.containers)
                var empty: Array[PieceState] = []
                s.crates[lane] = empty
                if not auto:
                    t += TRIP + GradeRules.value(s, &"dispatch_time", 1.5)
        var avail := shop.available_steps()
        avail.sort_custom(func(a: UpgradeDef, b: UpgradeDef) -> bool: return a.cost < b.cost)
        if not avail.is_empty() and s.tokens >= avail[0].cost:
            t += TRIP
            for step in avail:
                if shop.buy(step):
                    bought += 1
                    print("  %5.1f min  BOUGHT %-20s %6.0f  (balance %.0f)" % [t / 60.0, step.id, step.cost, s.tokens])
    print("CLEAR FLOOR at %.1f min after %d purchases" % [t / 60.0, bought])
    quit(0)

func _roll() -> PieceState:
    return PieceState.roll(rng, GradeRules.quality_mean(s), GradeRules.start_contamination(s), s.def.source.quality_spread)

## Seconds the line needs per container at the current automation level.
func _per_container() -> float:
    var scan := GradeRules.value(s, &"scan_time", 1.0)
    var step := 0.16 / GradeRules.value(s, &"belt_speed", 0.25)   # the next one rolls up
    var release := GradeRules.value(s, &"release_time", 2.0)
    if GradeRules.has(s, &"auto_sort") and GradeRules.has(s, &"auto_scan"):
        return maxf(release, scan + step)
    if GradeRules.has(s, &"auto_release"):
        return maxf(release, CYCLE / 2.0 + scan + step)
    return CYCLE + scan + step

## The player sorts by the true values; the classifier by its reading.
func _lane(p: PieceState) -> StringName:
    if GradeRules.has(s, &"auto_sort") and GradeRules.has(s, &"auto_scan"):
        var r := HallRules.auto_read(p, s, rng)
        if GradeRules.has(s, &"rescan") and HallRules.doubtful(r, s):
            r = Vector2(p.quality, p.contamination)
        return HallRules.auto_lane(r, s)
    return HallRules.auto_lane(Vector2(p.quality, p.contamination), s)
