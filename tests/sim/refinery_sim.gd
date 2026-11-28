extends SceneTree
## Headless balance sim for the Refinery (Grade 03). A modelled player runs one batch
## at a time: pulls a sample (SAMPLE s), sets the dials (DIALS s) to within ±SKILL of
## the sweet spot at FEED, runs it (venting whenever heat passes VENT_AT, 1 s each),
## walks to E (TRIP), stabilizes, presses (PRESS s) and walks back. A full rack is
## sealed and dispatched; the cheapest affordable step is bought on each shop trip.
## Prints the minute of each purchase. Run: godot --headless -s res://tests/sim/refinery_sim.gd

const SAMPLE := 1.0
const DIALS := 3.0
const SKILL := 0.06
const FEED := 0.4
const VENT_AT := 0.8
const TRIP := 3.0
const PRESS := 1.0

func _init() -> void:
    var def: GradeDef = load(GradeDef.PATH % 3)
    var s := GradeState.new(def)
    var shop := Shop.new(def, s)
    var rng := RandomNumberGenerator.new()
    rng.seed = 3
    var t := 0.0
    var hopper := 1.0
    var heat := 0.0
    var runs := 0
    var bought := 0
    print("grade 3 (Refinery)")
    while not s.has(def.key_upgrade) and t < 3.0 * 3600.0:
        hopper = minf(hopper, GradeRules.value(s, &"hopper_capacity", 4.0))
        if hopper < 1.0:
            t += 1.0
            hopper += GradeRules.inflow(s) / 60.0
            continue
        hopper -= 1.0
        var p := PieceState.roll(rng, GradeRules.quality_mean(s), GradeRules.start_contamination(s), def.source.quality_spread)
        var spot := RefineryRules.sweet_spot(p)
        var m := RefineryRules.tune_match(spot + rng.randf_range(-SKILL, SKILL), spot, s)
        var run := RefineryRules.run_seconds(FEED, s)
        var peak := heat
        var vents := 0
        for i in int(run):
            heat = RefineryRules.heat_step(heat, FEED, 1.0, s)
            if heat > VENT_AT:
                heat = maxf(0.0, heat - GradeRules.value(s, &"vent", 0.3))
                vents += 1
            peak = maxf(peak, heat)
        var r := RefineryRules.run_result(p, FEED, m, peak, s)
        var made := RefineryRules.cells({"seed": r.seed, "purity": r.purity}, s)
        var dt := SAMPLE + DIALS + run + vents + TRIP + GradeRules.value(s, &"stabilize_time", 3.0) + PRESS
        if s.rack.size() + made.count > RefineryRules.rack_capacity(s):
            var rep := RefineryRules.rack_report(s.rack, s)
            s.tokens += rep.payout
            s.rack.clear()
            dt += GradeRules.value(s, &"dispatch_time", 1.5) + 1.0
        for i in made.count:
            s.rack.append(made["class"])
        t += dt
        hopper += dt * GradeRules.inflow(s) / 60.0
        heat = maxf(0.0, heat - GradeRules.value(s, &"cooling", 0.05) * (dt - run))
        runs += 1
        var avail := shop.available_steps()
        avail.sort_custom(func(a: UpgradeDef, b: UpgradeDef) -> bool: return a.cost < b.cost)
        if not avail.is_empty() and s.tokens >= avail[0].cost:
            t += TRIP
            for step in avail:
                if shop.buy(step):
                    bought += 1
                    print("  %5.1f min  BOUGHT %-20s %6.0f  (balance %.0f, run %d: %d%% pure, %d cells %s)" % [
                        t / 60.0, step.id, step.cost, s.tokens, runs, roundi(r.purity * 100.0), made.count,
                        RefineryRules.CLASSES[made["class"]]])
    print("OPEN INTAKE at %.1f min after %d purchases, %d runs" % [t / 60.0, bought, runs])
    quit(0)
