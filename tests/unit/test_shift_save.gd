extends RefCounted
## Mid-grade save: GradeState -> ShiftSave -> disk (inside a SaveSlot) -> GradeState
## keeps tokens, bought steps, box pieces, plans, the arm's wind and seen events.

func run(t: Callable) -> void:
    var def: GradeDef = load(GradeDef.PATH % 1)
    var s := GradeState.new(def)
    s.tokens = 123.5
    s.bought[&"visor"] = true
    s.bought[&"gloves"] = true
    var p := PieceState.new()
    p.quality = 0.4
    p.contamination = 0.25
    p.volume = 1.1
    s.box.append(p)
    s.plans_issued = true
    s.plan_round = 1
    s.plan_units = 7
    s.arm_wind = 42.0
    s.seen["start"] = true
    var slot := SaveSlot.new()
    slot.profile = ProfileState.new()
    slot.shift = s.to_save()
    var path := "user://test_shift_save.tres"
    ResourceSaver.save(slot, path)
    var loaded: SaveSlot = ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_IGNORE)
    DirAccess.remove_absolute(path)
    t.call(loaded != null and loaded.shift != null and loaded.shift.grade == 1, "the slot carries the shift")
    var r := GradeState.from_save(def, loaded.shift)
    t.call(is_equal_approx(r.tokens, 123.5) and r.bought.size() == 2 and r.visor_on, "tokens, bought steps, visor")
    t.call(r.box.size() == 1 and is_equal_approx(r.box[0].contamination, 0.25) and is_equal_approx(r.box[0].volume, 1.1),
        "box pieces")
    t.call(r.plans_issued and r.plan_round == 1 and r.plan_units == 7, "plan progress")
    t.call(is_equal_approx(r.arm_wind, 42.0) and r.seen.has("start"), "arm wind and seen events")
    t.call(SaveSlot.new().shift == null, "a fresh slot has no shift")

    var hall: GradeDef = load(GradeDef.PATH % 2)
    var h := GradeState.new(hall)
    var crate: Array[PieceState] = [p]
    h.crates[&"premium"] = crate
    h.sealed[&"premium"] = true
    h.dispatches = 3
    var hs := GradeState.from_save(hall, h.to_save())
    t.call(hs.crates[&"premium"].size() == 1 and hs.sealed.has(&"premium") and hs.dispatches == 3 and hs.visor_on,
        "Hall crates, seals and dispatches round-trip; visor stays on")

    var ref: GradeDef = load(GradeDef.PATH % 3)
    var g3 := GradeState.new(ref)
    g3.rack.assign([2, 1, 0])
    g3.cartridges.append({"seed": 0.4, "purity": 0.7, "stable": true})
    g3.hopper = 3
    g3.sealed[&"rack"] = true
    var r3 := GradeState.from_save(ref, g3.to_save())
    t.call(r3.rack == [2, 1, 0] and r3.cartridges.size() == 1 and is_equal_approx(r3.cartridges[0].purity, 0.7)
        and r3.hopper == 3 and r3.sealed.has(&"rack"), "Refinery rack, cartridges, hopper and seal round-trip")

    var asm: GradeDef = load(GradeDef.PATH % 4)
    var g4 := GradeState.new(asm)
    g4.cells.append({"charge": 101.5, "cls": 2, "defect": true, "tested": true, "checked": false})
    g4.held = {"charge": 90.0, "cls": 0, "defect": false, "tested": false, "checked": false}
    g4.frame.assign([{"charge": 99.0, "cls": 1, "defect": false, "tested": true, "checked": true}, {}, {}, {}])
    g4.tester = {"charge": 80.0, "cls": 1, "defect": false, "tested": true, "checked": false}
    g4.stand = &"passed"
    var r4 := GradeState.from_save(asm, g4.to_save())
    t.call(r4.cells.size() == 2 and is_equal_approx(r4.cells[0].charge, 101.5) and r4.cells[0].defect and r4.cells[0].cls == 2
        and r4.cells[1].charge == 90.0 and r4.held.is_empty(), "Assembly rack round-trips; a held cell goes back on it")
    t.call(r4.frame.size() == 4 and r4.frame[0].checked and r4.frame[1].is_empty() and is_equal_approx(r4.tester.charge, 80.0)
        and r4.stand == &"", "Assembly frame and tester round-trip; a battery at the stand comes back to N")

    var planet: GradeDef = load(GradeDef.PATH % 5)
    var g5 := GradeState.new(planet)
    g5.waiting = 7
    g5.links_on = {&"road_n": true, &"lane_s": false}
    g5.shipments.append({"roads": [&"road_n"], "seas": [&"lane_n"], "count": 6, "pay": 20.0, "trucks": 1,
        "road": 6.0, "port": 3.0, "sea": 12.0, "t": 4.5, "paid": false})
    g5.disruptions.append({"kind": &"storm", "target": &"lane_n", "warn": 0.0, "left": 12.0})
    g5.delivered = 42
    var r5 := GradeState.from_save(planet, g5.to_save())
    t.call(r5.disruptions.size() == 1 and r5.disruptions[0].target == &"lane_n" and r5.disruptions[0].left == 12.0
        and r5.delivered == 42, "Planet disruptions and the delivered count round-trip")
    t.call(r5.waiting == 7 and r5.links_on.get(&"road_n", false) and not r5.links_on.get(&"lane_s", false),
        "Planet waiting cargo and lit links round-trip")
    t.call(r5.shipments.size() == 1 and r5.shipments[0].t == 4.5 and r5.shipments[0].roads == [&"road_n"]
        and r5.shipments[0].count == 6, "Planet shipment under way round-trips with its progress")
