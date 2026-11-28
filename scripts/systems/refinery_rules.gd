class_name RefineryRules
extends RefCounted
## The Refinery's reactor and cell rules (level-3-plant.md), pure and autoload-free.
## A batch is a PieceState: volume = mass, quality = potential (fixed: it never grows),
## contamination. Its resonance sweet spot is set by the feedstock. A run's quality is
## how close the dial stayed to the (drifting) spot; feed trades purity and heat for
## speed; overheating only slows a run. Cells come in classes C / B / A by purity.
## Every number is grade data (GradeDef.base_stats via GradeRules.value), placeholders
## until playtest.

const CLASSES := ["C", "B", "A"]
const MAX_HEAT := 1.5   ## The reactor throttles long before this; the gauge stops here.
## Processes (level-3-plant.md: fast / balanced / precision): run time, purity and
## extra recovery. Laboratory steps unlock them in this order ("processes" stat).
const PROCESSES := {&"balanced": [1.0, 1.0, 0.0], &"fast": [0.6, 0.8, 0.0], &"precision": [1.5, 1.15, 0.05]}
const PROCESS_ORDER := [&"balanced", &"fast", &"precision"]

## The processes this shift can use.
static func processes(state: GradeState) -> Array:
    return PROCESS_ORDER.slice(0, clampi(int(GradeRules.value(state, &"processes", 1.0)), 1, PROCESS_ORDER.size()))

## Where this batch's crystals "sing": 0.2..0.8, set by its potential and contamination.
static func sweet_spot(piece: PieceState) -> float:
    var f := fposmod(piece.quality * 7.31 + piece.contamination * 3.17 + piece.volume * 1.93, 1.0)
    return 0.2 + 0.6 * f

## 1 at the spot, falling linearly to 0 at ±res_window.
static func tune_match(dial: float, spot: float, state: GradeState) -> float:
    var w := GradeRules.value(state, &"res_window", 0.15)
    return clampf(1.0 - absf(dial - spot) / maxf(w, 0.001), 0.0, 1.0)

## Seconds a run takes at this feed (0..1), before any overheating slowdown.
static func run_seconds(feed: float, state: GradeState, process: StringName = &"balanced") -> float:
    return GradeRules.value(state, &"run_time", 12.0) * (1.5 - clampf(feed, 0.0, 1.0)) * PROCESSES[process][0]

## Heat after dt seconds of running: feed heats (more with a second line on the same
## loop), the loop cools (not while it leaks); never below 0.
static func heat_step(heat: float, feed: float, dt: float, state: GradeState, leaking: bool = false) -> float:
    var up := GradeRules.value(state, &"heat_rate", 0.12) * 2.0 * clampf(feed, 0.0, 1.0)
    if GradeRules.has(state, &"second_line"):
        up *= 1.5
    var down := 0.0 if leaking else GradeRules.value(state, &"cooling", 0.05)
    return clampf(heat + (up - down) * dt, 0.0, MAX_HEAT)

## Run speed factor: an overheated reactor throttles to half (nothing is destroyed).
static func throttle(heat: float) -> float:
    return 0.5 if heat > 1.0 else 1.0

## The run summary (M3.2) and the cartridge it yields.
static func run_result(piece: PieceState, feed: float, avg_match: float, peak_heat: float, state: GradeState,
        process: StringName = &"balanced") -> Dictionary:
    var top := minf(0.98, GradeRules.value(state, &"yield_max", 0.85) + PROCESSES[process][2])
    var recovered := lerpf(0.3, top, clampf(avg_match, 0.0, 1.0))
    var purity := clampf(avg_match * (1.0 - 0.5 * piece.contamination) * (1.0 - 0.3 * clampf(feed, 0.0, 1.0))
        * PROCESSES[process][1], 0.0, 1.0)
    return {"recovered": recovered, "purity": purity, "unrecovered": 1.0 - recovered,
        "heat": heat_label(peak_heat), "seed": piece.volume * piece.quality * recovered}

static func heat_label(peak: float) -> String:
    if peak > 1.0:
        return "OVERHEATED"
    return "HIGH" if peak > 0.8 else "NOMINAL"

## Cell class index (0 = C, 1 = B, 2 = A) for a purity.
static func cell_class(purity: float, state: GradeState) -> int:
    if purity >= GradeRules.value(state, &"class_a", 0.8):
        return 2
    return 1 if purity >= GradeRules.value(state, &"class_b", 0.6) else 0

## What a cartridge presses into: {count, class}.
static func cells(cartridge: Dictionary, state: GradeState) -> Dictionary:
    return {"count": maxi(1, ceili(cartridge.seed / GradeRules.value(state, &"cell_seed", 0.25))),
        "class": cell_class(cartridge.purity, state)}

static func rack_capacity(state: GradeState) -> int:
    return int(GradeRules.value(state, &"rack_capacity", 8.0))

## What a rack pays when dispatched (also the M3.5 manifest's numbers).
static func rack_report(rack: Array, state: GradeState) -> Dictionary:
    var base: float = state.def.product.base_value
    var mults := [1.0, GradeRules.value(state, &"mult_b", 1.5), GradeRules.value(state, &"mult_a", 2.2)]
    var payout := 0.0
    var count := [0, 0, 0]
    for c: int in rack:
        payout += base * mults[c]
        count[c] += 1
    var part := rack.size() < rack_capacity(state)
    if part:
        payout *= 1.0 - GradeRules.value(state, &"part_penalty", 0.2)
    var top := count.find(count.max())
    return {"cells": rack.size(), "class": CLASSES[top], "part": part, "payout": payout, "containers": rack.size()}

## Where the automatic tuner sets the dial: off the spot by auto_error (manual tuning
## can do better — the manual-action bonus).
static func auto_dial(spot: float, state: GradeState) -> float:
    return clampf(spot + GradeRules.value(state, &"auto_error", 0.06), 0.0, 1.0)

## A poor run leaves residue (level-3-plant.md): the unrecovered half of the batch goes
## back to the hopper to be reprocessed; null when the run recovered enough.
static func residue(piece: PieceState, result: Dictionary, state: GradeState) -> PieceState:
    if result.recovered >= GradeRules.value(state, &"residue_below", 0.6):
        return null
    var r := PieceState.new()
    r.volume = piece.volume * 0.5
    r.quality = piece.quality * result.unrecovered
    r.contamination = piece.contamination
    return r

## PATCH's run report: what share of purity each cause cost (in %).
static func losses(piece: PieceState, feed: float, avg_match: float) -> Dictionary:
    return {"tuning": roundi((1.0 - clampf(avg_match, 0.0, 1.0)) * 100.0), "feed": roundi(30.0 * clampf(feed, 0.0, 1.0)),
        "contamination": roundi(50.0 * piece.contamination)}

## Seconds until heat passes 1.0 at this feed (0 when already over), -1 when never.
static func overheat_in(heat: float, feed: float, state: GradeState, leaking: bool = false) -> float:
    if heat >= 1.0:
        return 0.0
    var net := heat_step(1.0, feed, 1.0, state, leaking) - 1.0   # heat per second from here
    return (1.0 - heat) / net if net > 0.0 else -1.0
