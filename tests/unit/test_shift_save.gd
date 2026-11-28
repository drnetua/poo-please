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
