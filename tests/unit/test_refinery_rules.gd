extends RefCounted
## RefineryRules: the sweet spot is set by the feedstock and stays in range; the match
## peaks at the spot; feed trades purity and heat for speed; recovery is capped and
## potential never grows; overheating only slows; cell classes; the rack's payout.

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
