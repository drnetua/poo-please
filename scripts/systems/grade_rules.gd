class_name GradeRules
extends RefCounted
## Effective stats of the current shift: the base value from data, changed by every
## effect of every bought step with that stat, branch by branch in step order.
## Switches (arms, auto_unload, ...) are stats that are on when > 0.
## Pure and autoload-free so it unit-tests headlessly.

## Every stat name a StatEffect may use (the data test checks against this).
const STATS := [&"inflow", &"quality", &"contamination", &"box_capacity", &"tray_capacity",
    &"clean_rate", &"break_speed", &"handin_time", &"scoop_capacity", &"arm_interval",
    &"plan_bonus", &"arms", &"auto_unload", &"estimate", &"qc", &"box_monitor",
    &"tray_scale", &"sand_tint",
    &"habitats", &"belt_speed", &"scan_time", &"clean_time", &"clean_amount", &"crate_capacity",
    &"premium_q", &"premium_c", &"premium_mult", &"misfit_mult", &"part_penalty",
    &"belt_buffer", &"jam_chance", &"repair_time", &"manual_clear", &"patch_auto", &"diagnostics",
    &"rescan", &"auto_scan", &"scan_noise", &"auto_release", &"auto_sort", &"release_time",
    &"auto_seal", &"auto_dispatch", &"dispatch_time", &"manual_bonus", &"quota",
    &"res_window", &"run_time", &"heat_rate", &"cooling", &"vent", &"drift", &"yield_max",
    &"class_b", &"class_a", &"mult_b", &"mult_a", &"cell_seed", &"rack_capacity",
    &"stabilize_time", &"hopper_capacity",
    &"processes", &"second_line", &"auto_load", &"auto_tune", &"auto_error", &"recipes", &"auto_transfer",
    &"analysis", &"lab_error", &"forecast", &"heat_forecast", &"residue_below", &"leak_chance",
    &"charge_mean", &"charge_spread", &"defect_chance", &"test_time", &"deep_check_time", &"balance_speed",
    &"balance_loss", &"pass_stability", &"stand_time", &"frame_slots",
    &"test_accuracy", &"auto_test", &"sort_bins", &"matcher", &"auto_sort", &"sort_error", &"auto_balance",
    &"auto_balance_cap", &"auto_stand", &"auto_feed", &"defect_detection", &"auto_passports", &"fault_chance", &"line_value",
    &"works_storage", &"trucks", &"ships", &"truck_cap", &"ship_cap", &"truck_speed", &"ship_speed",
    &"port_time", &"battery_value", &"routes", &"route_hints",
    &"lane_cap", &"disruption_rate", &"disruption_time", &"max_disruptions", &"forecast_lead", &"observation_lead",
    &"honest_lead", &"auto_route_delay", &"confession_at", &"summary", &"hand_log", &"observation", &"honest_forecast",
    &"predictive", &"auto_route"]

static func stat(state: GradeState, name: StringName, base: float) -> float:
    var v := base
    if state == null or state.def == null:
        return v
    for branch in state.def.branches:
        for step in branch.steps:
            if not state.has(step):
                continue
            for e: StatEffect in step.effects:
                if e.stat != name:
                    continue
                match e.mode:
                    StatEffect.Mode.SET: v = e.value
                    StatEffect.Mode.ADD: v += e.value
                    StatEffect.Mode.MUL: v *= e.value
    return v

## Source stats whose base comes from GradeDef.source when base_stats has none.
const SOURCE_STATS := [&"inflow", &"quality", &"contamination"]

## A grade-specific stat: its base from GradeDef.base_stats (or the source's, or
## `fallback`), changed by bought effects like any other stat.
static func value(state: GradeState, name: StringName, fallback: float = 0.0) -> float:
    var base: float = fallback
    if state != null and state.def != null:
        if state.def.base_stats.has(String(name)):
            base = float(state.def.base_stats[String(name)])
        elif name in SOURCE_STATS and state.def.source != null:
            base = float(state.def.source.get(String(name)))
    return stat(state, name, base)

## A switch stat (0 = off).
static func has(state: GradeState, name: StringName) -> bool:
    return stat(state, name, 0.0) > 0.0

static func box_capacity(state: GradeState) -> int:
    return int(stat(state, &"box_capacity", state.def.box_capacity))

static func tray_capacity(state: GradeState) -> int:
    return int(stat(state, &"tray_capacity", state.def.tray_capacity))

## Pieces per minute.
static func inflow(state: GradeState) -> float:
    return stat(state, &"inflow", state.def.source.inflow)

static func quality_mean(state: GradeState) -> float:
    return clampf(stat(state, &"quality", state.def.source.quality), 0.0, 1.0)

static func start_contamination(state: GradeState) -> float:
    return clampf(stat(state, &"contamination", state.def.source.contamination), 0.0, 1.0)

## Multiplier on how fast shaking cleans.
static func clean_rate(state: GradeState) -> float:
    return stat(state, &"clean_rate", 1.0)

## Shake speed above which a held piece strains (screen heights per second).
static func break_speed(state: GradeState) -> float:
    return stat(state, &"break_speed", Cleaning.BREAK_SPEED)

static func handin_seconds(state: GradeState) -> float:
    return stat(state, &"handin_time", state.def.handin_seconds)

## Pieces one scoop dig takes; 0 = bare hand.
static func scoop_capacity(state: GradeState) -> int:
    return int(stat(state, &"scoop_capacity", 0.0))

static func arm_interval(state: GradeState) -> float:
    return maxf(0.1, stat(state, &"arm_interval", state.def.arm_interval))

## Size factor of the tray (visual and physical; Tray steps add to it).
static func tray_scale(state: GradeState) -> float:
    return stat(state, &"tray_scale", 1.0)

## Index into GradeDef.sand_colors (Filler steps set it).
static func sand_tint(state: GradeState) -> int:
    return int(stat(state, &"sand_tint", 0.0))

## Multiplier on plan bonuses.
static func plan_bonus(state: GradeState) -> float:
    return stat(state, &"plan_bonus", 1.0)

## A dispatch pulled by hand pays a speed bonus once the grade has auto-dispatch
## (glossary: manual action helps). Shared by the Hall and the Refinery.
static func manual_payout(payout: float, manual: bool, state: GradeState) -> float:
    if manual and has(state, &"auto_dispatch"):
        return payout * (1.0 + value(state, &"manual_bonus", 0.1))
    return payout
