extends RefCounted
## HallRules: premium fit vs mis-sort, standard, part-full penalty, cleaning lowers
## contamination only, lane cycling, inflow by habitats; automation: the classifier's
## lanes, doubtful readings, the manual dispatch bonus, auto-read noise; diagnostics.

func _p(q: float, c: float) -> PieceState:
    var p := PieceState.new()
    p.quality = q
    p.contamination = c
    p.volume = 1.0
    return p

func run(t: Callable) -> void:
    var def: GradeDef = load(GradeDef.PATH % 2)
    var s := GradeState.new(def)
    var cap := HallRules.crate_capacity(s)
    t.call(cap == 6, "base crate holds 6")
    var good := _p(0.7, 0.1)
    var bad := _p(0.3, 0.5)
    t.call(HallRules.fits_premium(good, s) and not HallRules.fits_premium(bad, s), "premium thresholds")
    var base: float = def.product.base_value
    var full_good := []
    for i in cap:
        full_good.append(_p(0.7, 0.1))
    var r := HallRules.crate_report(full_good, HallRules.PREMIUM, s)
    var plain: float = Economy.report(full_good, base).payout
    t.call(is_equal_approx(r.payout, plain * 1.6) and r.fit == cap and not r.part, "a full premium crate of fits pays x1.6")
    var mis := HallRules.crate_report([bad], HallRules.PREMIUM, s)
    t.call(mis.misfit == 1 and is_equal_approx(mis.payout, Economy.report([bad], base).payout * 0.6 * 0.8),
        "a mis-sorted container pays x0.6; part-full -20%")
    var std := HallRules.crate_report([good], HallRules.STANDARD, s)
    t.call(is_equal_approx(std.payout, Economy.report([good], base).payout * 0.8) and std.part, "standard pays plain value (part-full)")
    var dirty := _p(0.4, 0.6)
    HallRules.clean(dirty, s)
    t.call(is_equal_approx(dirty.contamination, 0.3) and dirty.quality == 0.4, "cleaning lowers contamination only")
    t.call(HallRules.next_lane(HallRules.PREMIUM) == HallRules.STANDARD and HallRules.next_lane(HallRules.CLEANING) == HallRules.PREMIUM,
        "the diverter cycles three lanes")
    t.call(is_equal_approx(HallRules.inflow(s), def.source.inflow), "one habitat feeds the belt")
    s.bought[&"habitats_4"] = true
    t.call(is_equal_approx(HallRules.inflow(s), def.source.inflow * 4.0), "habitats multiply the inflow")

    var a := GradeState.new(def)
    t.call(HallRules.auto_lane(Vector2(0.7, 0.1), a) == HallRules.PREMIUM, "classifier: a fit goes Premium")
    t.call(HallRules.auto_lane(Vector2(0.7, 0.5), a) == HallRules.CLEANING, "classifier: good but dirty goes to Cleaning")
    t.call(HallRules.auto_lane(Vector2(0.3, 0.1), a) == HallRules.STANDARD, "classifier: poor goes Standard")
    t.call(HallRules.doubtful(Vector2(0.6, 0.1), a) and not HallRules.doubtful(Vector2(0.9, 0.0), a),
        "readings near a threshold are doubtful")
    var rng := RandomNumberGenerator.new()
    rng.seed = 7
    var worst := 0.0
    for i in 200:
        var rd := HallRules.auto_read(good, a, rng)
        worst = maxf(worst, maxf(absf(rd.x - good.quality), absf(rd.y - good.contamination)))
    t.call(worst > 0.0 and worst <= 0.12 + 0.0001, "auto readings stay within scan_noise")
    t.call(HallRules.dispatch_payout(100.0, true, a) == 100.0, "no manual bonus before auto-dispatch")
    a.bought[&"auto_dispatch"] = true
    t.call(is_equal_approx(HallRules.dispatch_payout(100.0, true, a), 110.0) and HallRules.dispatch_payout(100.0, false, a) == 100.0,
        "a pull by hand pays +10% once auto-dispatch exists")
    var snap := {"belt": 3, "buffer": 7, "jammed": false, "cleaning": 0, "crates_blocked": false}
    t.call(HallRules.bottleneck(snap) == &"none", "diagnostics: flowing")
    snap.belt = 7
    t.call(HallRules.bottleneck(snap) == &"inspection", "diagnostics: a full belt points at inspection")
    snap.cleaning = 3
    t.call(HallRules.bottleneck(snap) == &"cleaning", "diagnostics: a cleaning queue")
    snap.crates_blocked = true
    t.call(HallRules.bottleneck(snap) == &"dispatch", "diagnostics: crates waiting for DISPATCH")
    snap.jammed = true
    t.call(HallRules.bottleneck(snap) == &"jam", "diagnostics: a jam first")
    snap = {"belt": 0, "buffer": 7, "jammed": false, "cleaning": 0, "crates_blocked": false}
    t.call(HallRules.bottleneck(snap) == &"inflow", "diagnostics: an empty belt points at inflow")
