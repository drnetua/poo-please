extends RefCounted
## Shop step gating: a step is locked until the previous step in its branch is bought;
## a branch can open or close on a one-time event.

func run(t: Callable) -> void:
    var step1 := UpgradeDef.new()
    step1.id = &"s1"
    step1.cost = 10.0
    var step2 := UpgradeDef.new()
    step2.id = &"s2"
    step2.cost = 20.0
    step2.is_key = true
    var branch := BranchDef.new()
    branch.steps = [step1, step2]
    var def := GradeDef.new()
    def.branches = [branch]
    var s := GradeState.new(def)
    s.tokens = 100.0
    var shop := Shop.new(def, s)
    var avail := shop.available_steps()
    t.call(avail.size() == 1 and avail[0] == step1, "only the first step is available")
    t.call(not shop.can_buy(step2), "the locked step cannot be bought")
    t.call(shop.buy(step1), "first step buys")
    t.call(shop.available_steps()[0] == step2, "second step unlocks after the first")
    t.call(shop.buy(step2) and s.has(step2), "key step buys once unlocked")

    var visor := UpgradeDef.new()
    visor.id = &"visor"
    visor.cost = 5.0
    var other := UpgradeDef.new()
    other.id = &"other"
    var b2 := BranchDef.new()
    b2.steps = [visor]
    var b3 := BranchDef.new()
    b3.steps = [other]
    var gated := GradeDef.new()
    gated.branches = [b2, b3]
    gated.gate_upgrade = visor
    var gs := GradeState.new(gated)
    gs.tokens = 100.0
    var gshop := Shop.new(gated, gs)
    t.call(gshop.available_steps() == [visor] and not gshop.can_buy(other), "only the visor is offered before it is bought")
    t.call(gshop.buy(visor) and other in gshop.available_steps(), "the catalog opens after the visor")

    var before := UpgradeDef.new()
    before.id = &"before"
    var after := UpgradeDef.new()
    after.id = &"after"
    var closing := BranchDef.new()
    closing.steps = [before]
    closing.closes_on = "confession"
    var opening := BranchDef.new()
    opening.steps = [after]
    opening.opens_on = "confession"
    var story := GradeDef.new()
    story.branches = [closing, opening]
    var ss := GradeState.new(story)
    var sshop := Shop.new(story, ss)
    t.call(sshop.available_steps() == [before], "a branch that opens on an event is hidden before it")
    ss.seen["confession"] = true
    t.call(sshop.available_steps() == [after], "after the event it opens, and a closing branch is gone")
