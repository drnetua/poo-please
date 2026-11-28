extends RefCounted
## GradeRules: bought steps' effects change stats in branch order (SET / ADD / MUL);
## a step may carry several effects; unbought steps are ignored; switches; the visor gate.

func _eff(stat: StringName, value: float, mode: int) -> StatEffect:
    var e := StatEffect.new()
    e.stat = stat
    e.value = value
    e.mode = mode
    return e

func _step(id: StringName, effects: Array) -> UpgradeDef:
    var u := UpgradeDef.new()
    u.id = id
    u.effects.assign(effects)
    return u

func run(t: Callable) -> void:
    var set8 := _step(&"a", [_eff(&"inflow", 8.0, StatEffect.Mode.SET)])
    var add2 := _step(&"b", [_eff(&"inflow", 2.0, StatEffect.Mode.ADD)])
    var tray := _step(&"c", [_eff(&"inflow", 2.0, StatEffect.Mode.MUL), _eff(&"tray_capacity", 6.0, StatEffect.Mode.ADD)])
    var arms := _step(&"d", [_eff(&"arms", 1.0, StatEffect.Mode.SET)])
    var b1 := BranchDef.new()
    b1.steps = [set8, add2]
    var b2 := BranchDef.new()
    b2.steps = [tray, arms]
    var def := GradeDef.new()
    def.branches = [b1, b2]
    def.source = SourceDef.new()
    def.source.inflow = 6.0
    def.source.quality = 0.3
    var s := GradeState.new(def)
    t.call(GradeRules.inflow(s) == 6.0, "base from data when nothing is bought")
    s.bought[&"c"] = true
    t.call(GradeRules.inflow(s) == 12.0 and GradeRules.tray_capacity(s) == 18, "one step, two effects")
    s.bought[&"a"] = true
    s.bought[&"b"] = true
    t.call(GradeRules.inflow(s) == 20.0, "branch order: SET 8, ADD 2, then MUL 2")
    t.call(is_equal_approx(GradeRules.quality_mean(s), 0.3), "unbought and other stats untouched")
    t.call(GradeRules.clean_rate(s) == 1.0 and GradeRules.scoop_capacity(s) == 0, "defaults: rate 1, bare hand")
    t.call(GradeRules.break_speed(s) == Cleaning.BREAK_SPEED, "break speed defaults to Cleaning's")
    t.call(not GradeRules.has(s, &"arms"), "switch off until bought")
    s.bought[&"d"] = true
    t.call(GradeRules.has(s, &"arms"), "switch on once bought")

    def.base_stats = {"crate_capacity": 6.0}
    var cap := _step(&"e", [_eff(&"crate_capacity", 10.0, StatEffect.Mode.SET)])
    b2.steps.append(cap)
    t.call(GradeRules.value(s, &"crate_capacity", 1.0) == 6.0, "value(): base from base_stats")
    t.call(GradeRules.value(s, &"missing", 3.0) == 3.0, "value(): fallback when no base")
    s.bought[&"e"] = true
    t.call(GradeRules.value(s, &"crate_capacity", 1.0) == 10.0, "value(): effects apply over the base")

    var gate := UpgradeDef.new()
    gate.id = &"visor"
    def.gate_upgrade = gate
    var s2 := GradeState.new(def)
    s2.tokens = 10.0
    t.call(not s2.visor_on and s2.buy(gate) and s2.visor_on, "buying the gate turns the visor on")
    t.call(is_equal_approx(GradeRules.value(s, &"quality", 9.0), GradeRules.quality_mean(s)), "value(): source stats use the source's base")
