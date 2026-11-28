extends SceneTree
## Headless balance sim for the collect -> hand-in -> shop loop. A modelled player
## collects min(inflow, HAND_RATE) pieces a minute, shakes each for SHAKE_SECONDS,
## hands the box in when full, and buys the cheapest available step. Prints the
## minute of each purchase so grade length is visible before playtest.
## Run: godot --headless -s res://tests/sim/balance_sim.gd -- <grade_number>

const HAND_RATE := 8.0        ## Pieces a minute a player handles by hand.
const SHAKE_SECONDS := 1.0
const SHAKE_SPEED := 4.0      ## Screen heights per second.
const HANDIN_TRIP := 3.0      ## Extra seconds to turn to E and back.

func _init() -> void:
    var n := 1
    var args := OS.get_cmdline_user_args()
    if args.size() > 0:
        n = int(args[0])
    var def: GradeDef = load(GradeDef.PATH % n)
    if def == null or def.product == null or def.source == null:
        printerr("no playable grade data for grade %d" % n)
        quit(1)
        return
    _simulate(def)
    quit(0)

func _simulate(def: GradeDef) -> void:
    var s := GradeState.new(def)
    var shop := Shop.new(def, s)
    var rng := RandomNumberGenerator.new()
    rng.seed = 1
    var t := 0.0
    var due := 0.0
    print("grade %d (%s)" % [def.number, def.place])
    while not s.has(def.key_upgrade) and t < 4.0 * 3600.0:
        t += 1.0
        due += minf(GradeRules.inflow(s), HAND_RATE) / 60.0
        while due >= 1.0:
            due -= 1.0
            var p := PieceState.roll(rng, GradeRules.quality_mean(s), GradeRules.start_contamination(s))
            Cleaning.step(p, SHAKE_SPEED, SHAKE_SECONDS, GradeRules.clean_rate(s), 0.0)
            s.box.append(p)
            t += SHAKE_SECONDS
        if s.box.size() >= GradeRules.box_capacity(s):
            var r := Economy.hand_in_box(s)
            t += def.handin_seconds + HANDIN_TRIP
            print("  %5.1f min  hand-in %d samples  +%.0f  (balance %.0f)" % [t / 60.0, r.samples, r.payout, s.tokens])
        var avail := shop.available_steps()
        avail.sort_custom(func(a: UpgradeDef, b: UpgradeDef) -> bool: return a.cost < b.cost)
        for step in avail:
            if shop.buy(step):
                print("  %5.1f min  BOUGHT %s (%.0f)" % [t / 60.0, step.id, step.cost])
                break
    print("key upgrade at %.1f min" % (t / 60.0))
