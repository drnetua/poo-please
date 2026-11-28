extends RefCounted
## AssemblyRules: capacity is the sum; stability is the weakest against the strongest;
## the class needs both stability and the worst cell; balancing evens the line and
## costs capacity, more at a higher rate; a defect or low stability fails the stand;
## payout by class; the M4.2 passport's values; rolled cells.

func _c(charge: float, cls: int = 2, defect: bool = false) -> Dictionary:
    return {"charge": charge, "cls": cls, "defect": defect, "tested": true, "checked": false}

func run(t: Callable) -> void:
    var def: GradeDef = load(GradeDef.PATH % 4)
    var s := GradeState.new(def)
    var even := [_c(100.0), _c(100.0), _c(100.0), _c(100.0)]
    var weak := [_c(100.0), _c(100.0), _c(100.0), _c(60.0)]
    t.call(AssemblyRules.capacity(even) == 400.0 and AssemblyRules.capacity([_c(50.0), {}]) == 50.0, "capacity is the sum")
    t.call(AssemblyRules.stability(even) == 1.0 and is_equal_approx(AssemblyRules.stability(weak), 0.6),
        "one weak cell drags the battery down")
    t.call(AssemblyRules.is_full(even) and not AssemblyRules.is_full([_c(1.0), {}]), "a frame is full when no slot is empty")
    t.call(AssemblyRules.battery_class(even, s) == 2 and AssemblyRules.battery_class(weak, s) == 0, "class by stability")
    var one_b := [_c(100.0), _c(100.0, 1), _c(100.0), _c(100.0)]
    t.call(AssemblyRules.battery_class(one_b, s) == 1, "the worst cell caps the class")

    var spread := [_c(80.0), _c(120.0), _c(100.0), _c(95.0)]
    var slow := AssemblyRules.balance_step(spread, 0.3, 1.0, s)
    var fast := AssemblyRules.balance_step(spread, 1.0, 1.0, s)
    var slow_f := spread.map(func(c: Dictionary) -> Dictionary: return c.duplicate())
    var fast_f := spread.map(func(c: Dictionary) -> Dictionary: return c.duplicate())
    AssemblyRules.apply_charges(slow_f, slow)
    AssemblyRules.apply_charges(fast_f, fast)
    t.call(AssemblyRules.stability(fast_f) > AssemblyRules.stability(slow_f) and AssemblyRules.stability(slow_f) > AssemblyRules.stability(spread),
        "balancing evens the line, faster at a higher rate")
    var lost_slow := AssemblyRules.capacity(spread) - AssemblyRules.capacity(slow_f)
    var lost_fast := AssemblyRules.capacity(spread) - AssemblyRules.capacity(fast_f)
    t.call(lost_slow > 0.0 and lost_fast > lost_slow * 3.0, "balancing costs capacity, more at a higher rate (%.2f / %.2f)" % [lost_slow, lost_fast])
    t.call(AssemblyRules.balance_step(spread, 0.0, 1.0, s) == [80.0, 120.0, 100.0, 95.0], "rate 0 does nothing")

    t.call(AssemblyRules.stand_passes(even, s), "an even sound battery passes")
    t.call(not AssemblyRules.stand_passes([_c(100.0), _c(100.0, 2, true), _c(100.0), _c(100.0)], s), "a defect fails the stand")
    t.call(not AssemblyRules.stand_passes(weak, s), "low stability fails the stand")

    var base: float = def.product.base_value
    t.call(is_equal_approx(AssemblyRules.payout(even, s), base * 4.0 * 2.2) and is_equal_approx(AssemblyRules.payout(weak, s), base * 3.6),
        "payout per 100 capacity by class")
    var p := AssemblyRules.passport([_c(103.0, 0), _c(103.0, 0), _c(103.0, 0), _c(103.0, 0)], s)
    t.call(p.cells == 4 and p.capacity == 412 and p.stability == 100 and p["class"] == "C", "the passport's values")

    var rng := RandomNumberGenerator.new()
    rng.seed = 4
    var defects := 0
    var classes := [0, 0, 0]
    for i in 500:
        var c := AssemblyRules.roll_cell(rng, s)
        defects += int(c.defect)
        classes[c.cls] += 1
        if absf(c.charge - 100.0) > 30.0 or c.tested or c.checked:
            t.call(false, "a rolled cell is untested, charge near the mean (%s)" % [c])
            return
    t.call(defects > 10 and defects < 80 and classes.min() > 50, "rolled cells: some defects, all classes (%d, %s)" % [defects, classes])
    t.call(AssemblyRules.frame_slots(s) == 4 and AssemblyRules.rack_capacity(s) == 8, "a 4-slot frame, an 8-cell rack")

    var rack := [_c(80.0), _c(104.0), {"charge": 101.0, "cls": 2, "defect": true, "tested": true, "checked": true},
        {"charge": 100.0, "cls": 2, "defect": false, "tested": false, "checked": false}, _c(120.0)]
    var line := [_c(100.0), _c(102.0), {}, {}]
    t.call(AssemblyRules.match_pick(line, rack) == 1, "the matcher takes the usable cell nearest the line's charge")
    t.call(AssemblyRules.match_pick([{}, {}], rack) == 1, "an empty line starts from the middle of the usable cells")
    t.call(AssemblyRules.match_pick(line, [rack[2], rack[3]]) == -1, "known defects and untested cells are never picked")
    var off_spot := 0
    var r2 := RandomNumberGenerator.new()
    r2.seed = 7
    for i in 200:
        if AssemblyRules.match_pick(line, rack, 30.0, r2) != 1:
            off_spot += 1
    t.call(off_spot > 10, "the automatic sorter's error sometimes picks worse (%d of 200)" % off_spot)
    var sorted := rack.duplicate()
    AssemblyRules.sort_rack(sorted)
    t.call(not sorted[0].tested and sorted[1].charge == 80.0 and sorted[-1].charge == 120.0, "sorting bins: untested first, then by charge")
    t.call(AssemblyRules.auto_target(s) < GradeRules.value(s, &"class_a", 0.95), "the automatic balancer stops short of class A")
    t.call(not AssemblyRules.quick_reveals(s, rng), "a plain quick test shows no defect")
    s.bought[&"defect_detection"] = true
    t.call(AssemblyRules.quick_reveals(s, rng), "PATCH's detection shows every defect")

    var off := GradeState.new(def)
    t.call(AssemblyOffline.apply(off, 3600.0, rng).batteries == 0, "offline: nothing without full automation")
    for id in [&"auto_test", &"auto_sort", &"auto_balance", &"continuous_testing", &"auto_passports", &"auto_ship", &"patch_patrol"]:
        off.bought[id] = true
    var o := AssemblyOffline.apply(off, 3600.0, rng)
    var once := AssemblyOffline.apply(GradeState.from_save(def, off.to_save()), 300.0, rng)
    t.call(o.batteries > 0 and o.key == "UI_OFFLINE_ASSEMBLY" and is_equal_approx(off.tokens, o.payout), "offline: batteries shipped and paid (%d)" % o.batteries)
    t.call(o.batteries <= once.batteries + 3, "offline is capped at %d s (%d vs %d)" % [AssemblyOffline.CAP, o.batteries, once.batteries])
