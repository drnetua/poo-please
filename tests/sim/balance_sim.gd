extends SceneTree
## Headless balance sim: earn a fixed income per tick, greedily buy the cheapest
## available step, and print ticks-to-each-upgrade so grade length is visible before
## playtest. Run: godot --headless -s res://tests/sim/balance_sim.gd -- <grade_number>

func _init() -> void:
    var n := 1
    var args := OS.get_cmdline_user_args()
    if args.size() > 0:
        n = int(args[0])
    var def: GradeDef = load("res://data/grades/grade_%02d.tres" % n)
    if def == null:
        printerr("no grade data for grade %d" % n)
        quit(1)
        return
    _simulate(def)
    quit(0)

func _simulate(def: GradeDef) -> void:
    var s := GradeState.new(def)
    var shop := Shop.new(def, s)
    var income: float = maxf(def.product.base_value if def.product != null else 1.0, 1.0)
    var total := 0
    for b in def.branches:
        total += b.steps.size()
    print("grade %d (%s): %d upgrade steps, income %.1f/tick" % [def.number, def.place, total, income])
    var bought := 0
    var tick := 0
    while bought < total and tick < 100000:
        tick += 1
        s.tokens += income
        var avail := shop.available_steps()
        avail.sort_custom(func(a: UpgradeDef, b: UpgradeDef) -> bool: return a.cost < b.cost)
        for step in avail:
            if shop.can_buy(step):
                shop.buy(step)
                bought += 1
                print("  t=%d  bought %s (cost %.0f)" % [tick, step.id, step.cost])
                break
    print("done: %d/%d steps in %d ticks" % [bought, total, tick])
