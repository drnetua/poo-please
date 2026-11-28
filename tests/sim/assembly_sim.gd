extends SceneTree
## Headless balance sim for the Assembly Works (Grade 04). A modelled player fills one
## frame at a time: tests cells from the rack (HANDLE s per move + test_time), keeps
## the frame_slots most even of what was tested (the rest stay on the rack, tagged),
## deep-checks a cell with CHECK_P (deep_check_time; a defect is discarded), balances
## at RATE until the class the cells allow (A if all are A, else B, else just passing),
## walks to E (TRIP), runs the stand, seals and dispatches. A failed battery comes back
## and every cell in it is deep-checked. The cheapest affordable step is bought on each
## shop trip. Prints the minute of each purchase.
## Run: godot --headless -s res://tests/sim/assembly_sim.gd

const HANDLE := 0.6
const CHECK_P := 0.3
const RATE := 0.5
const TRIP := 2.0
const SPARE := 0.5   ## Extra cells tested per frame slot, to have some to match.

var s: GradeState
var rng := RandomNumberGenerator.new()
var t := 0.0
var rack: Array = []
var due := 0.0

func _init() -> void:
    var def: GradeDef = load(GradeDef.PATH % 4)
    s = GradeState.new(def)
    var shop := Shop.new(def, s)
    rng.seed = 4
    for i in 4:
        rack.append(AssemblyRules.roll_cell(rng, s))
    var bought := 0
    var batteries := 0
    var fails := 0
    print("grade 4 (Assembly Works)")
    while not s.has(def.key_upgrade) and t < 3.0 * 3600.0:
        var frame := _fill(AssemblyRules.frame_slots(s))
        var target := _target(frame)
        while AssemblyRules.stability(frame) < target:
            AssemblyRules.apply_charges(frame, AssemblyRules.balance_step(frame, RATE, 0.1, s))
            _wait(0.1)
        _wait(TRIP + HANDLE + 0.6 + GradeRules.value(s, &"stand_time", 3.0))
        if not AssemblyRules.stand_passes(frame, s):
            fails += 1
            for c in frame:
                c.suspect = true
                rack.append(c)
            _wait(TRIP)
            continue
        _wait(2.0 * HANDLE + GradeRules.value(s, &"dispatch_time", 1.5) + TRIP)
        s.tokens += AssemblyRules.payout(frame, s)
        batteries += 1
        var avail := shop.available_steps()
        avail.sort_custom(func(a: UpgradeDef, b: UpgradeDef) -> bool: return a.cost < b.cost)
        if not avail.is_empty() and s.tokens >= avail[0].cost:
            _wait(2.0 * TRIP)
            for step in avail:
                if shop.buy(step):
                    bought += 1
                    print("  %5.1f min  BOUGHT %-16s %6.0f  (balance %.0f, battery %d: %s, %d%%)" % [t / 60.0, step.id,
                        step.cost, s.tokens, batteries, AssemblyRules.CLASSES[AssemblyRules.battery_class(frame, s)],
                        roundi(AssemblyRules.stability(frame) * 100.0)])
    print("PERFECT BALANCE at %.1f min after %d purchases, %d batteries, %d stand failures" % [t / 60.0, bought, batteries, fails])
    quit(0)

## Time passes; cells arrive on the rack.
func _wait(dt: float) -> void:
    t += dt
    due += dt * GradeRules.inflow(s) / 60.0
    while due >= 1.0:
        due -= 1.0
        if rack.size() < AssemblyRules.rack_capacity(s):
            rack.append(AssemblyRules.roll_cell(rng, s))

## Test enough cells (deep-checking some), deep-check every suspect from a failed
## battery, discard defects found, then keep the most even run of `slots` by charge;
## the rest stay on the rack.
func _fill(slots: int) -> Array:
    var want := slots + int(ceil(slots * SPARE))
    while true:
        var tested := rack.filter(func(c: Dictionary) -> bool: return c.tested)
        var fresh := rack.filter(func(c: Dictionary) -> bool: return not c.tested)
        if tested.size() >= slots and (tested.size() >= want or fresh.is_empty()):
            break
        if fresh.is_empty():
            _wait(1.0)
            continue
        var c: Dictionary = fresh[0]
        _wait(2.0 * HANDLE + GradeRules.value(s, &"test_time", 1.0))
        c.tested = true
        if rng.randf() < CHECK_P:
            _check(c)
    for c in rack.filter(func(x: Dictionary) -> bool: return x.get("suspect", false) and not x.checked):
        _wait(2.0 * HANDLE)
        _check(c)
    var tested := rack.filter(func(c: Dictionary) -> bool: return c.tested)
    if tested.size() < slots:
        return _fill(slots)
    tested.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.charge < b.charge)
    var best := 0
    for i in tested.size() - slots + 1:
        if tested[i + slots - 1].charge / tested[i].charge < tested[best + slots - 1].charge / tested[best].charge:
            best = i
    var frame := tested.slice(best, best + slots)
    for c in frame:
        rack.erase(c)
        _wait(2.0 * HANDLE)
    return frame

func _check(c: Dictionary) -> void:
    _wait(GradeRules.value(s, &"deep_check_time", 3.0))
    c.checked = true
    if c.defect:
        rack.erase(c)
        _wait(HANDLE)

## How even the player balances: A when every cell is A, B when the worst is B, else
## just over the stand's bar.
func _target(frame: Array) -> float:
    var worst := 2
    for c in frame:
        worst = mini(worst, c.cls)
    if worst == 2:
        return GradeRules.value(s, &"class_a", 0.95)
    if worst == 1:
        return GradeRules.value(s, &"class_b", 0.85)
    return GradeRules.value(s, &"pass_stability", 0.75) + 0.03
