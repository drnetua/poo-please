extends RefCounted
## GradeRules: bought steps change stats in branch order (SET / ADD / MUL);
## unbought steps and other stats are ignored. Also the visor gate in GradeState.

func _step(id: StringName, stat: StringName, value: float, mode: int) -> UpgradeDef:
    var u := UpgradeDef.new()
    u.id = id
    u.stat = stat
    u.value = value
    u.mode = mode
    return u

func run(t: Callable) -> void:
    var set8 := _step(&"a", &"inflow", 8.0, UpgradeDef.Mode.SET)
    var add2 := _step(&"b", &"inflow", 2.0, UpgradeDef.Mode.ADD)
    var mul2 := _step(&"c", &"inflow", 2.0, UpgradeDef.Mode.MUL)
    var other := _step(&"d", &"quality", 0.5, UpgradeDef.Mode.ADD)
    var b1 := BranchDef.new()
    b1.steps = [set8, add2]
    var b2 := BranchDef.new()
    b2.steps = [mul2, other]
    var def := GradeDef.new()
    def.branches = [b1, b2]
    def.source = SourceDef.new()
    def.source.inflow = 6.0
    def.source.quality = 0.3
    var s := GradeState.new(def)
    t.call(GradeRules.inflow(s) == 6.0, "base from data when nothing is bought")
    s.bought[&"c"] = true
    t.call(GradeRules.inflow(s) == 12.0, "MUL applies")
    s.bought[&"a"] = true
    s.bought[&"b"] = true
    t.call(GradeRules.inflow(s) == 20.0, "branch order: SET 8, ADD 2, then MUL 2")
    t.call(is_equal_approx(GradeRules.quality_mean(s), 0.3), "unbought steps are ignored")
    t.call(GradeRules.clean_rate(s) == 1.0, "clean rate defaults to 1")

    var gate := UpgradeDef.new()
    gate.id = &"visor"
    def.gate_upgrade = gate
    var s2 := GradeState.new(def)
    s2.tokens = 10.0
    t.call(not s2.visor_on and s2.buy(gate) and s2.visor_on, "buying the gate turns the visor on")
