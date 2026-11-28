extends RefCounted
## PATCH's shift report (HallTally) and the Hall's minimal offline progress
## (HallOffline): nothing without full automation, capped, full crates only,
## a jam stops it unless PATCH repairs by himself.

const AUTO := [&"scanner_fast", &"scanner_faster", &"scanner_auto", &"diverter_powered", &"sort_auto",
    &"crate_small", &"crate_large", &"auto_seal", &"hatch_fast", &"auto_dispatch"]

func run(t: Callable) -> void:
    var tally := HallTally.new()
    tally.seconds = 120.0
    tally.released = 30
    tally.downtime = 12.4
    tally.add_crate({"misfit": 2}, 50.0)
    var r := tally.summary(false)
    t.call(r.flow == 15.0 and r.rejects == 2 and r.downtime == 12 and r.crates == 1, "report: flow per minute, rejects, downtime")
    tally.summary()
    t.call(tally.released == 0 and tally.summary().flow == 0.0, "a report starts a new period")

    var def: GradeDef = load(GradeDef.PATH % 2)
    t.call(def.offline_model == HallOffline, "the Hall uses its own offline rule")
    var rng := RandomNumberGenerator.new()
    rng.seed = 3
    var s := GradeState.new(def)
    t.call(HallOffline.apply(s, 3600.0, rng).containers == 0, "manual line: nothing happens while away")
    for id in AUTO:
        s.bought[id] = true
    s.bought[&"habitats_2"] = true
    s.bought[&"habitats_4"] = true
    s.bought[&"patch_auto"] = true
    var per := maxf(60.0 / HallRules.inflow(s), GradeRules.value(s, &"release_time", 2.0))
    var most := int(HallOffline.CAP / per)
    var o := HallOffline.apply(s, 3600.0, rng)
    t.call(o.containers > 0 and o.containers <= most, "automated: containers flow, capped (%d of %d)" % [o.containers, most])
    t.call(o.crates > 0 and s.dispatches == o.crates and is_equal_approx(s.tokens, o.payout), "full crates dispatched and paid")
    var cap := HallRules.crate_capacity(s)
    t.call(s.crates[HallRules.PREMIUM].size() < cap and s.crates[HallRules.STANDARD].size() < cap, "part-full crates wait")
    t.call(o.key == "UI_OFFLINE_HALL", "its own report line")
    var stopped := 0
    for i in 20:
        var r2 := RandomNumberGenerator.new()
        r2.seed = i
        var fresh := GradeState.new(def)
        fresh.bought = s.bought.duplicate()
        fresh.bought.erase(&"patch_auto")
        if HallOffline.apply(fresh, 3600.0, r2).containers < most:
            stopped += 1
    t.call(stopped > 10, "without PATCH's rounds a jam stops the line (%d of 20)" % stopped)
