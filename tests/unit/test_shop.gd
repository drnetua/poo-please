extends RefCounted
## Shop step gating: a step is locked until the previous step in its branch is bought.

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
