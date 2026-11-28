extends SceneTree
## Headless balance sim for the Hall (Grade 02). A modelled player handles one
## container per CYCLE seconds (+ scan time) when one is waiting: scans it, sends
## premium fits to Premium, dirty good ones to Cleaning (they come back after
## clean_time), the rest to Standard. Full crates are sealed and dispatched
## (DISPATCH trip), and the cheapest affordable step is bought on each shop trip.
## Prints the minute of each purchase. Run: godot --headless -s res://tests/sim/hall_sim.gd

const CYCLE := 2.0      ## Seconds per container besides the scan (diverter + release).
const TRIP := 3.0       ## Seconds to turn to another room and back.

func _init() -> void:
    var def: GradeDef = load(GradeDef.PATH % 2)
    var s := GradeState.new(def)
    var shop := Shop.new(def, s)
    var rng := RandomNumberGenerator.new()
    rng.seed = 2
    for lane in HallRules.CRATE_LANES:
        var empty: Array[PieceState] = []
        s.crates[lane] = empty
    var t := 0.0
    var due := 0.0
    var queue: Array[PieceState] = []
    var cleaning: Array = []   ## [ready_time, piece]
    var work := 0.0
    var bought := 0
    print("grade 2 (Hall)")
    while not s.has(def.key_upgrade) and t < 3.0 * 3600.0:
        t += 1.0
        due += HallRules.inflow(s) / 60.0
        while due >= 1.0:
            due -= 1.0
            queue.append(PieceState.roll(rng, GradeRules.quality_mean(s), GradeRules.start_contamination(s), def.source.quality_spread))
        for c in cleaning.duplicate():
            if c[0] <= t:
                cleaning.erase(c)
                queue.push_front(c[1])
        work += 1.0
        var cycle: float = CYCLE + GradeRules.value(s, &"scan_time", 1.0)
        if work >= cycle and not queue.is_empty():
            work = 0.0
            var p: PieceState = queue.pop_front()
            if HallRules.fits_premium(p, s):
                s.crates[HallRules.PREMIUM].append(p)
            elif p.quality >= GradeRules.value(s, &"premium_q", 0.55):
                HallRules.clean(p, s)
                cleaning.append([t + GradeRules.value(s, &"clean_time", 4.0), p])
            else:
                s.crates[HallRules.STANDARD].append(p)
        for lane in HallRules.CRATE_LANES:
            if s.crates[lane].size() >= HallRules.crate_capacity(s):
                var r := HallRules.crate_report(s.crates[lane], lane, s)
                s.tokens += r.payout
                var empty: Array[PieceState] = []
                s.crates[lane] = empty
                t += TRIP + 1.5
        var avail := shop.available_steps()
        avail.sort_custom(func(a: UpgradeDef, b: UpgradeDef) -> bool: return a.cost < b.cost)
        if not avail.is_empty() and s.tokens >= avail[0].cost:
            t += TRIP
            for step in avail:
                if shop.buy(step):
                    bought += 1
                    print("  %5.1f min  BOUGHT %-14s %6.0f  (balance %.0f)" % [t / 60.0, step.id, step.cost, s.tokens])
    print("CLEAR FLOOR at %.1f min after %d purchases" % [t / 60.0, bought])
    quit(0)
