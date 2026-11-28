extends SceneTree
## Headless balance sim for the full loop. A modelled player works the tray (a bare
## hand takes one piece per HAND_CYCLE seconds; a scoop takes scoop_capacity pieces per
## SCOOP_CYCLE), shakes each load for SHAKE_SECONDS, hands the box in when full (or
## auto-unload does), keeps a bought arm wound, and buys the cheapest affordable steps
## on each trip to the shop. Prints the minute of each purchase so grade length is
## visible before playtest.
## Run: godot --headless -s res://tests/sim/balance_sim.gd -- <grade_number>

const HAND_CYCLE := 6.5      ## Seconds per piece by hand (reach, lift, shake, drop).
const SCOOP_CYCLE := 4.0     ## Seconds per scoop load (1.6 s dig, shake, pour, move).
const SHAKE_SECONDS := 1.0
const SHAKE_SPEED := 4.0     ## Screen heights per second.
const TRIP := 3.0            ## Seconds to turn to another room and back.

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
    var tray := 1.0
    var work := 0.0
    var arm_t := 0.0
    var bought := 0
    print("grade %d (%s)" % [def.number, def.place])
    while not s.has(def.key_upgrade) and t < 4.0 * 3600.0:
        t += 1.0
        tray = minf(tray + GradeRules.inflow(s) / 60.0, GradeRules.tray_capacity(s))
        if GradeRules.has(s, &"arms"):
            arm_t += 1.0
            if arm_t >= GradeRules.arm_interval(s) and tray >= 1.0 and _room(s):
                arm_t = 0.0
                tray -= 1.0
                s.box.append(_piece(s, rng, false))
        work += 1.0
        var cap := GradeRules.scoop_capacity(s)
        var cycle := SCOOP_CYCLE if cap > 0 else HAND_CYCLE
        if work >= cycle and tray >= 1.0:
            work = 0.0
            for i in mini(maxi(cap, 1), int(tray)):
                if not _room(s):
                    break
                tray -= 1.0
                s.box.append(_piece(s, rng, true))
        if not _room(s):
            t += _hand_in(s)
        if _shop_trip(s, shop):
            t += TRIP
            for step in _cheapest(shop):
                if shop.buy(step):
                    bought += 1
                    t += 1.5
                    if step == def.gate_upgrade:
                        s.plans_issued = not def.plans.is_empty()
                    print("  %5.1f min  BOUGHT %-16s %6.0f  (balance %.0f)" % [t / 60.0, step.id, step.cost, s.tokens])
    print("key upgrade at %.1f min after %d purchases" % [t / 60.0, bought])

func _room(s: GradeState) -> bool:
    return s.box.size() < GradeRules.box_capacity(s)

func _piece(s: GradeState, rng: RandomNumberGenerator, cleaned: bool) -> PieceState:
    var p := PieceState.roll(rng, GradeRules.quality_mean(s), GradeRules.start_contamination(s))
    if cleaned:
        Cleaning.step(p, SHAKE_SPEED, SHAKE_SECONDS, GradeRules.clean_rate(s), 0.0, GradeRules.break_speed(s))
    return p

## Hand the box in; returns the player's time spent (none with auto-unload).
func _hand_in(s: GradeState) -> float:
    var r := Economy.hand_in_box(s)
    Plans.on_hand_in(s, r.samples)
    if GradeRules.has(s, &"auto_unload"):
        return 0.0
    return GradeRules.handin_seconds(s) + TRIP

## Go shopping when the cheapest available step is affordable.
func _shop_trip(s: GradeState, shop: Shop) -> bool:
    var c := _cheapest(shop)
    return not c.is_empty() and s.tokens >= c[0].cost

func _cheapest(shop: Shop) -> Array[UpgradeDef]:
    var avail := shop.available_steps()
    avail.sort_custom(func(a: UpgradeDef, b: UpgradeDef) -> bool: return a.cost < b.cost)
    return avail
