extends RefCounted
## OfflineShift: only a wound arm works offline, for at most its remaining wind; a
## full box stops it unless auto-unload hands it in (paid, plans counted).

func _state(arms: bool, auto: bool) -> GradeState:
    var def: GradeDef = load(GradeDef.PATH % 1)
    var s := GradeState.new(def)
    if arms:
        s.bought[&"robot_arm"] = true
    if auto:
        s.bought[&"auto_unload"] = true
    return s

func run(t: Callable) -> void:
    var rng := RandomNumberGenerator.new()
    rng.seed = 7
    var none := _state(false, false)
    none.arm_wind = 300.0
    t.call(OfflineShift.apply(none, 600.0, rng).pieces == 0, "no arm, no offline work")

    var s := _state(true, false)
    s.arm_wind = 18.0   # 3 pieces at 6 s
    var r := OfflineShift.apply(s, 600.0, rng)
    t.call(r.pieces == 3 and s.box.size() == 3 and s.arm_wind == 0.0, "limited by the wind")
    var s2 := _state(true, false)
    s2.arm_wind = 300.0
    r = OfflineShift.apply(s2, 600.0, rng)
    t.call(s2.box.size() == 5 and r.handins == 0 and s2.tokens == 0.0, "a full box stops it without auto-unload")
    var s3 := _state(true, false)
    s3.arm_wind = 300.0
    r = OfflineShift.apply(s3, 12.0, rng)
    t.call(r.pieces == 2 and is_equal_approx(s3.arm_wind, 288.0), "limited by the time away")
    var s4 := _state(true, true)
    s4.arm_wind = 300.0
    r = OfflineShift.apply(s4, 600.0, rng)
    t.call(r.handins > 0 and s4.tokens > 0.0 and is_equal_approx(r.payout, s4.tokens), "auto-unload hands in and pays")
