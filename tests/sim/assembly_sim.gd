extends SceneTree
## Headless balance sim for the Assembly Works (Grade 04). A modelled player fills one
## frame at a time: tests cells from the rack (HANDLE s per move + test_time; nothing
## with the automatic tester), deep-checks a cell with CHECK_P (defects are known with
## PATCH's detection), fills the frame slot by slot with the cell nearest the line's
## charge (by hand, with the matcher, or by the auto-sorter's blurred pick), balances at RATE to the class the
## cells allow (the automatic balancer's target once it is bought), walks to E (TRIP;
## not with continuous testing), runs the stand, seals (not with automatic passports)
## and dispatches (not with auto-dispatch). A failed battery comes back and every cell
## in it is deep-checked. Breakdowns cost PATCH's repair (or a call / hand clearing).
## Plans pay. The cheapest affordable step is bought on each shop trip.
## Prints the minute of each purchase. Run: godot --headless -s res://tests/sim/assembly_sim.gd

const HANDLE := 0.6
const CHECK_P := 0.3
const RATE := 0.5
const AUTO_RATE := 0.6
const TRIP := 2.0
const HAND_CLEAR := 4.0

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
    var classes := [0, 0, 0]
    print("grade 4 (Assembly Works)")
    while not s.has(def.key_upgrade) and t < 3.0 * 3600.0:
        var frame := _fill(AssemblyRules.frame_slots(s))
        _balance(frame)
        _fault()
        _wait((0.0 if _has(&"auto_stand") else TRIP + HANDLE) + 0.6 + GradeRules.value(s, &"stand_time", 3.0))
        if not AssemblyRules.stand_passes(frame, s):
            fails += 1
            for c in frame:
                c.suspect = true
                rack.append(c)
            _wait(0.0 if _has(&"auto_stand") else TRIP)
            continue
        var manual := not _has(&"auto_dispatch")
        _wait((0.0 if _has(&"auto_passports") else HANDLE) + (HANDLE + TRIP if manual else 1.5) + GradeRules.value(s, &"dispatch_time", 1.5))
        s.tokens += GradeRules.manual_payout(AssemblyRules.payout(frame, s), manual, s)
        Plans.on_hand_in(s, frame.size())
        batteries += 1
        classes[AssemblyRules.battery_class(frame, s)] += 1
        var avail := shop.available_steps()
        avail.sort_custom(func(a: UpgradeDef, b: UpgradeDef) -> bool: return a.cost < b.cost)
        if not avail.is_empty() and s.tokens >= avail[0].cost:
            _wait(2.0 * TRIP)
            for step in avail:
                if shop.buy(step):
                    bought += 1
                    print("  %5.1f min  BOUGHT %-20s %6.0f  (balance %.0f, battery %d: %d cells, %s, %d%%)" % [t / 60.0, step.id,
                        step.cost, s.tokens, batteries, frame.size(), AssemblyRules.CLASSES[AssemblyRules.battery_class(frame, s)],
                        roundi(AssemblyRules.stability(frame) * 100.0)])
    print("PERFECT BALANCE at %.1f min after %d purchases, %d batteries (C/B/A %s), %d stand failures" % [t / 60.0, bought,
        batteries, classes, fails])
    quit(0)

func _has(stat: StringName) -> bool:
    return GradeRules.has(s, stat)

## Time passes; cells arrive on the rack.
func _wait(dt: float) -> void:
    t += dt
    due += dt * GradeRules.inflow(s) / 60.0
    while due >= 1.0:
        due -= 1.0
        if rack.size() < AssemblyRules.rack_capacity(s):
            rack.append(AssemblyRules.roll_cell(rng, s))

## A breakdown after a use: PATCH by himself, or the player calls him.
func _fault() -> void:
    if rng.randf() < GradeRules.value(s, &"fault_chance", 0.04):
        _wait(GradeRules.value(s, &"repair_time", 8.0) + (0.0 if _has(&"patch_auto") else HAND_CLEAR))

## Fill the frame slot by slot: test cells as they come (deep-checking some), drop
## defects found, deep-check every suspect from a failed battery, and place the usable
## cell nearest the line's charge (the auto-sorter's pick is blurred by sort_error).
func _fill(slots: int) -> Array:
    var line := []
    line.resize(slots)
    line.fill({})
    for i in slots:
        while rack.filter(func(c: Dictionary) -> bool: return AssemblyRules.usable(c)).size() < mini(3, slots - i):
            var fresh := rack.filter(func(c: Dictionary) -> bool: return not c.tested)
            if fresh.is_empty():
                if rack.any(func(c: Dictionary) -> bool: return AssemblyRules.usable(c)):
                    break
                _wait(1.0)
                continue
            _test(fresh[0])
        for c in rack.filter(func(x: Dictionary) -> bool: return x.get("suspect", false) and not x.checked):
            _wait(2.0 * HANDLE)
            _check(c)
            if c.defect:
                rack.erase(c)
        var auto := _has(&"auto_sort")
        var pick := AssemblyRules.match_pick(line, rack, GradeRules.value(s, &"sort_error", 8.0) if auto else 0.0, rng)
        if pick < 0:
            _wait(1.0)
            pick = -1
        while pick < 0:
            var fresh := rack.filter(func(c: Dictionary) -> bool: return not c.tested)
            if fresh.is_empty():
                _wait(1.0)
            else:
                _test(fresh[0])
            pick = AssemblyRules.match_pick(line, rack)
        line[i] = rack.pop_at(pick)
        _wait(0.5 if auto else (HANDLE if _has(&"matcher") else 2.0 * HANDLE))
    return line

func _test(c: Dictionary) -> void:
    var auto := _has(&"auto_test")
    _wait(0.0 if auto else 2.0 * HANDLE + GradeRules.value(s, &"test_time", 1.0))
    c.tested = true
    if c.defect and AssemblyRules.quick_reveals(s, rng):
        c.checked = true
    elif not _has(&"defect_detection") and rng.randf() < CHECK_P:
        _check(c)
    if c.checked and c.defect:
        rack.erase(c)
        _wait(0.0 if _has(&"auto_feed") else HANDLE)

func _check(c: Dictionary) -> void:
    _wait(GradeRules.value(s, &"deep_check_time", 3.0))
    c.checked = true

## By hand: A when every cell is A, B when the worst is B, else just over the stand's
## bar. Once the line runs by itself (continuous testing), the automatic balancer's
## target at its rate.
func _balance(frame: Array) -> void:
    var auto := _has(&"auto_balance") and _has(&"auto_stand")
    var target := AssemblyRules.auto_target(s) if auto else _target(frame)
    while AssemblyRules.stability(frame) < target:
        AssemblyRules.apply_charges(frame, AssemblyRules.balance_step(frame, AUTO_RATE if auto else RATE, 0.1, s))
        _wait(0.1)

func _target(frame: Array) -> float:
    var worst := 2
    for c in frame:
        worst = mini(worst, c.cls)
    if worst == 2:
        return GradeRules.value(s, &"class_a", 0.95)
    if worst == 1:
        return GradeRules.value(s, &"class_b", 0.85)
    return GradeRules.value(s, &"pass_stability", 0.75) + 0.03
