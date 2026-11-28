extends RefCounted
## RefineryRules: the sweet spot is set by the feedstock and stays in range; the match
## peaks at the spot; feed trades purity and heat for speed; recovery is capped and
## potential never grows; overheating only slows; cell classes; the rack's payout;
## processes, the second line's heat, leaks, residue, the auto tuner, the loss report,
## the overheat forecast; offline (RefineryOffline) only with full automation.

func _p(q: float, c: float, v: float = 1.0) -> PieceState:
    var p := PieceState.new()
    p.quality = q
    p.contamination = c
    p.volume = v
    return p

func run(t: Callable) -> void:
    var def: GradeDef = load(GradeDef.PATH % 3)
    var s := GradeState.new(def)
    var a := _p(0.5, 0.35)
    var b := _p(0.62, 0.35)
    var spot := RefineryRules.sweet_spot(a)
    t.call(spot >= 0.2 and spot <= 0.8 and spot == RefineryRules.sweet_spot(_p(0.5, 0.35)), "the spot is stable per batch, 0.2..0.8")
    t.call(not is_equal_approx(spot, RefineryRules.sweet_spot(b)), "another feedstock shifts the spot")
    t.call(RefineryRules.tune_match(spot, spot, s) == 1.0, "match is 1 at the spot")
    t.call(RefineryRules.tune_match(spot + 0.2, spot, s) == 0.0, "match is 0 outside the window")
    t.call(RefineryRules.tune_match(spot + 0.05, spot, s) > RefineryRules.tune_match(spot + 0.1, spot, s), "closer sings louder")
    t.call(RefineryRules.run_seconds(1.0, s) < RefineryRules.run_seconds(0.2, s), "more feed runs faster")
    var hot := RefineryRules.heat_step(0.0, 1.0, 5.0, s)
    var cool := RefineryRules.heat_step(0.0, 0.2, 5.0, s)
    t.call(hot > cool and RefineryRules.heat_step(0.5, 0.0, 100.0, s) == 0.0, "feed heats, the loop cools to 0")
    t.call(RefineryRules.throttle(1.2) == 0.5 and RefineryRules.throttle(0.9) == 1.0, "overheating throttles to half")
    var fast := RefineryRules.run_result(a, 1.0, 1.0, 0.5, s)
    var slow := RefineryRules.run_result(a, 0.0, 1.0, 0.5, s)
    t.call(fast.purity < slow.purity, "more feed: less pure")
    var best := RefineryRules.run_result(a, 0.5, 1.0, 0.2, s)
    var worst := RefineryRules.run_result(a, 0.5, 0.0, 0.2, s)
    t.call(is_equal_approx(best.recovered, 0.85) and is_equal_approx(worst.recovered, 0.3), "recovery 30%..yield_max")
    t.call(best.seed <= a.volume * a.quality and is_equal_approx(best.recovered + best.unrecovered, 1.0), "potential never grows")
    t.call(best.heat == "NOMINAL" and RefineryRules.run_result(a, 0.5, 1.0, 1.1, s).heat == "OVERHEATED", "heat label")
    t.call(RefineryRules.cell_class(0.85, s) == 2 and RefineryRules.cell_class(0.7, s) == 1 and RefineryRules.cell_class(0.3, s) == 0,
        "classes A / B / C by purity")
    var made := RefineryRules.cells({"seed": 0.4, "purity": 0.7}, s)
    t.call(made.count == 2 and made["class"] == 1, "a cartridge presses into cells")
    var full: Array[int] = [2, 2, 2, 2, 1, 1, 0, 0]
    var r := RefineryRules.rack_report(full, s)
    var base: float = def.product.base_value
    t.call(is_equal_approx(r.payout, base * (4 * 2.2 + 2 * 1.5 + 2)) and not r.part and r["class"] == "A", "a full rack pays by class")
    var part: Array[int] = [1]
    t.call(is_equal_approx(RefineryRules.rack_report(part, s).payout, base * 1.5 * 0.8), "a part-full rack: -20%")

    t.call(RefineryRules.processes(s) == [&"balanced"], "only balanced at first")
    s.bought[&"fast_process"] = true
    s.bought[&"precision_process"] = true
    t.call(RefineryRules.processes(s).size() == 3, "the Laboratory unlocks fast and precision")
    t.call(RefineryRules.run_seconds(0.5, s, &"fast") < RefineryRules.run_seconds(0.5, s, &"balanced")
        and RefineryRules.run_seconds(0.5, s, &"precision") > RefineryRules.run_seconds(0.5, s, &"balanced"), "fast is quicker, precision slower")
    var pb := RefineryRules.run_result(a, 0.5, 0.9, 0.2, s, &"balanced")
    var pf := RefineryRules.run_result(a, 0.5, 0.9, 0.2, s, &"fast")
    var pp := RefineryRules.run_result(a, 0.5, 0.9, 0.2, s, &"precision")
    t.call(pf.purity < pb.purity and pp.purity > pb.purity and pp.recovered > pb.recovered, "fast less pure; precision purer, recovers more")
    t.call(RefineryRules.heat_step(0.0, 0.5, 10.0, s, true) > RefineryRules.heat_step(0.0, 0.5, 10.0, s), "a leak stops the loop cooling")
    var h1 := RefineryRules.heat_step(0.0, 0.5, 10.0, s)
    s.bought[&"second_line"] = true
    t.call(RefineryRules.heat_step(0.0, 0.5, 10.0, s) > h1, "a second line shares (adds) heat")
    t.call(absf(RefineryRules.auto_dial(0.5, s) - 0.5) > 0.0 and RefineryRules.tune_match(RefineryRules.auto_dial(0.5, s), 0.5, s) < 1.0,
        "the automatic tuner is off the spot (a hand does better)")
    var poor := RefineryRules.run_result(a, 0.5, 0.1, 0.2, s)
    var res := RefineryRules.residue(a, poor, s)
    t.call(res != null and res.quality < a.quality and RefineryRules.residue(a, best, s) == null, "a poor run leaves residue; a good one does not")
    t.call(res.volume * res.quality + poor.seed <= a.volume * a.quality + 0.0001, "residue never adds potential")
    var lost := RefineryRules.losses(a, 0.5, 0.8)
    t.call(lost.tuning == 20 and lost.feed == 15 and lost.contamination == 18, "the run report's losses")
    t.call(RefineryRules.overheat_in(0.5, 1.0, s) > 0.0 and RefineryRules.overheat_in(0.0, 0.0, s) == -1.0
        and RefineryRules.overheat_in(1.2, 0.5, s) == 0.0, "overheat forecast")

    var rng := RandomNumberGenerator.new()
    rng.seed = 5
    var off := GradeState.new(def)
    t.call(RefineryOffline.apply(off, 3600.0, rng).runs == 0, "offline: nothing without full automation")
    for id in [&"auto_loading", &"auto_tuning", &"auto_transfer", &"auto_dispatch", &"patch_rounds"]:
        off.bought[id] = true
    off.hopper = 4
    var o := RefineryOffline.apply(off, 3600.0, rng)
    var most := int(RefineryOffline.CAP / RefineryRules.run_seconds(RefineryOffline.FEED, off))
    t.call(o.runs > 0 and o.runs <= most and o.key == "UI_OFFLINE_REFINERY", "offline: capped runs (%d of %d)" % [o.runs, most])
    t.call(is_equal_approx(off.tokens, o.payout) and off.dispatches == o.racks, "offline: only full racks paid")
    t.call(RefineryRules.heat_step(1.4, 1.0, 100.0, s, true) == RefineryRules.MAX_HEAT, "heat stops at the gauge's end")
