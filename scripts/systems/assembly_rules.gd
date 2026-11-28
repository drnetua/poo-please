class_name AssemblyRules
extends RefCounted
## The Assembly Works' rules (level-4-assembly.md, level-4-sheet.md), pure and
## autoload-free. A cell is a Dictionary {charge, cls (0 C, 1 B, 2 A), defect,
## tested, checked}; a frame is an Array of cells in line order where {} is an empty
## slot. Every number is a GradeDef.base_stats entry read through GradeRules.value.

const CLASSES := ["C", "B", "A"]

## A new cell from the Refineries: its class weighted by the source quality, its
## charge around charge_mean (higher classes a little higher), a hidden defect at
## defect_chance.
static func roll_cell(rng: RandomNumberGenerator, state: GradeState) -> Dictionary:
    var q := GradeRules.quality_mean(state)
    var r := rng.randf()
    var cls := 2 if r < q * 0.4 else (1 if r < q * 0.4 + 0.4 else 0)
    var mean := GradeRules.value(state, &"charge_mean", 100.0) * (0.95 + 0.05 * cls)
    var spread := GradeRules.value(state, &"charge_spread", 20.0)
    return {"charge": mean + rng.randf_range(-spread, spread), "cls": cls,
        "defect": rng.randf() < GradeRules.value(state, &"defect_chance", 0.08), "tested": false, "checked": false}

## The cells actually standing in the frame (empty slots skipped).
static func cells_in(frame: Array) -> Array:
    return frame.filter(func(c: Dictionary) -> bool: return not c.is_empty())

static func is_full(frame: Array) -> bool:
    return not frame.is_empty() and cells_in(frame).size() == frame.size()

## The battery's capacity: the sum of the charges.
static func capacity(frame: Array) -> float:
    var sum := 0.0
    for c in cells_in(frame):
        sum += c.charge
    return sum

## How even the cells are: the weakest against the strongest (one weak cell drags
## the whole battery down). 0 for an empty frame.
static func stability(frame: Array) -> float:
    var cells := cells_in(frame)
    if cells.is_empty():
        return 0.0
    var lo: float = cells[0].charge
    var hi: float = cells[0].charge
    for c in cells:
        lo = minf(lo, c.charge)
        hi = maxf(hi, c.charge)
    return clampf(lo / maxf(hi, 0.001), 0.0, 1.0)

## A from stability ≥ class_a and an A worst cell; B from ≥ class_b and a worst ≥ B.
static func battery_class(frame: Array, state: GradeState) -> int:
    var cells := cells_in(frame)
    if cells.is_empty():
        return 0
    var s := stability(frame)
    var by_stability := 2 if s >= GradeRules.value(state, &"class_a", 0.95) else (1 if s >= GradeRules.value(state, &"class_b", 0.85) else 0)
    var worst := 2
    for c in cells:
        worst = mini(worst, c.cls)
    return mini(by_stability, worst)

## One balancer step: each charge moves toward the mean (faster at a higher rate) and
## loses balance_loss × rate² × dt. Returns the new charges; the frame is unchanged.
static func balance_step(frame: Array, rate: float, dt: float, state: GradeState) -> Array[float]:
    var cells := cells_in(frame)
    var out: Array[float] = []
    if cells.is_empty():
        return out
    var mean := capacity(frame) / cells.size()
    var pull := minf(1.0, GradeRules.value(state, &"balance_speed", 0.25) * rate * dt)
    var loss := GradeRules.value(state, &"balance_loss", 1.0) * rate * rate * dt
    for c in cells:
        out.append(maxf(0.0, c.charge + (mean - c.charge) * pull - loss))
    return out

## Write charges from balance_step back into the frame's cells, in order.
static func apply_charges(frame: Array, charges: Array[float]) -> void:
    var i := 0
    for c in cells_in(frame):
        c.charge = charges[i]
        i += 1

## The stand passes a battery with no defective cell and enough stability.
static func stand_passes(frame: Array, state: GradeState) -> bool:
    return not cells_in(frame).any(func(c: Dictionary) -> bool: return c.defect) \
        and stability(frame) >= GradeRules.value(state, &"pass_stability", 0.75)

## Tokens for a dispatched battery: base value per 100 capacity × the class multiplier,
## and longer lines are worth more (line_value, from the Frame steps).
static func payout(frame: Array, state: GradeState) -> float:
    var mult := [1.0, GradeRules.value(state, &"mult_b", 1.5), GradeRules.value(state, &"mult_a", 2.2)]
    return state.def.product.base_value * capacity(frame) / 100.0 * mult[battery_class(frame, state)] \
        * (1.0 + GradeRules.value(state, &"line_value", 0.0))

## The M4.2 battery passport's values.
static func passport(frame: Array, state: GradeState) -> Dictionary:
    return {"cells": cells_in(frame).size(), "capacity": roundi(capacity(frame)),
        "stability": roundi(stability(frame) * 100.0), "class": CLASSES[battery_class(frame, state)]}

## Does a quick test show a hidden defect? Always with PATCH's defect detection,
## else at the tester's accuracy (0 at first).
static func quick_reveals(state: GradeState, rng: RandomNumberGenerator) -> bool:
    return GradeRules.has(state, &"defect_detection") or rng.randf() < GradeRules.value(state, &"test_accuracy", 0.0)

## Tested cells usable in a frame: not known to be defective.
static func usable(c: Dictionary) -> bool:
    return c.tested and not (c.checked and c.defect)

## The rack cell (index) whose charge best matches the frame: the mean of what stands
## in it, or the middle of the usable cells for an empty frame. `error` (charge units)
## blurs the choice: the automatic sorter's, while a hand (the matcher) has none.
## -1 when no usable cell waits.
static func match_pick(frame: Array, rack: Array, error: float = 0.0, rng: RandomNumberGenerator = null) -> int:
    var idx := []
    for i in rack.size():
        if usable(rack[i]):
            idx.append(i)
    if idx.is_empty():
        return -1
    var placed := cells_in(frame)
    var target := 0.0
    if placed.is_empty():
        var charges := idx.map(func(i: int) -> float: return rack[i].charge)
        charges.sort()
        target = charges[charges.size() / 2]
    else:
        target = capacity(frame) / placed.size()
    if rng != null and error > 0.0:
        target += rng.randf_range(-error, error)
    var best: int = idx[0]
    for i in idx:
        if absf(rack[i].charge - target) < absf(rack[best].charge - target):
            best = i
    return best

## Sorting bins: untested cells first (in arrival order), then tested ones by charge.
static func sort_rack(rack: Array) -> void:
    var fresh := rack.filter(func(c: Dictionary) -> bool: return not c.tested)
    var tested := rack.filter(func(c: Dictionary) -> bool: return c.tested)
    tested.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.charge < b.charge)
    rack.assign(fresh + tested)

## The stability the automatic balancer stops at (below class A: fine balancing by
## hand is the only way to the top class).
static func auto_target(state: GradeState) -> float:
    return GradeRules.value(state, &"auto_balance_cap", 0.9)

static func frame_slots(state: GradeState) -> int:
    return int(GradeRules.value(state, &"frame_slots", 4.0))

static func rack_capacity(state: GradeState) -> int:
    return int(GradeRules.value(state, &"rack_capacity", 8.0))
