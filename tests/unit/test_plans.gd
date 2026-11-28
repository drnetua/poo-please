extends RefCounted
## Plans: nothing before issue; each line's bonus paid once when crossed (only at
## hand-in); after the last line a new round starts with targets and bonuses scaled.

func _plan(units: int, bonus: float) -> PlanDef:
    var p := PlanDef.new()
    p.units = units
    p.bonus = bonus
    return p

func run(t: Callable) -> void:
    var def := GradeDef.new()
    def.plans = [_plan(20, 30.0), _plan(35, 60.0), _plan(50, 100.0)]
    def.plan_growth = 2.0
    t.call(GradeState.new(def).plans_issued, "a grade with no visor gate issues plans from the start")
    def.gate_upgrade = UpgradeDef.new()   # Grade 01: plans come with the visor
    var s := GradeState.new(def)
    t.call(Plans.on_hand_in(s, 25).is_empty() and s.plan_units == 0, "no plans before they are issued")
    s.plans_issued = true
    t.call(Plans.next(s) == def.plans[0], "the next plan is standard")
    var done := Plans.on_hand_in(s, 12)
    t.call(done.is_empty() and s.tokens == 0.0, "under the line: nothing paid")
    done = Plans.on_hand_in(s, 10)
    t.call(done == [def.plans[0]] and s.tokens == 30.0, "crossing standard pays its bonus once")
    done = Plans.on_hand_in(s, 30)
    t.call(done == [def.plans[1], def.plans[2]] and s.tokens == 190.0, "one hand-in can cross two lines")
    t.call(s.plan_round == 1 and s.plan_units == 0, "after overtime a new round starts")
    t.call(Plans.units_for(s, def.plans[0]) == 40 and is_equal_approx(Plans.bonus_for(s, def.plans[0]), 60.0),
        "the next round doubles targets and bonuses")
    var quota := UpgradeDef.new()
    quota.id = &"quota"
    var e := StatEffect.new()
    e.stat = &"quota"
    e.value = 1.25
    e.mode = StatEffect.Mode.MUL
    quota.effects.assign([e])
    var b := BranchDef.new()
    b.steps = [quota]
    def.branches = [b]
    s.plan_round = 0
    s.bought[&"quota"] = true
    t.call(Plans.units_for(s, def.plans[0]) == 25, "a quota step raises targets by 25% (M2.3)")
