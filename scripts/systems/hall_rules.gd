class_name HallRules
extends RefCounted
## The Hall's sorting and dispatch rules (level-2-hall.md), pure and autoload-free.
## Containers go down one of three lanes. Premium pays more for containers that fit
## (quality and cleanliness thresholds) and less for mis-sorted ones; Standard pays
## the plain value; Cleaning lowers contamination only and sends the container back.
## A part-full crate may be dispatched at a penalty. All numbers are grade data
## (GradeDef.base_stats via GradeRules.value), placeholders until playtest.

const PREMIUM := &"premium"
const STANDARD := &"standard"
const CLEANING := &"cleaning"
const LANES := [PREMIUM, STANDARD, CLEANING]
const CRATE_LANES := [PREMIUM, STANDARD]

## The diverter's next position.
static func next_lane(lane: StringName) -> StringName:
    return LANES[(LANES.find(lane) + 1) % LANES.size()]

## Does this container belong in the Premium crate?
static func fits_premium(piece: PieceState, state: GradeState) -> bool:
    return piece.quality >= GradeRules.value(state, &"premium_q", 0.55) \
        and piece.contamination <= GradeRules.value(state, &"premium_c", 0.3)

static func crate_capacity(state: GradeState) -> int:
    return int(GradeRules.value(state, &"crate_capacity", 6.0))

## What a crate pays when dispatched (also the M2.2 manifest's numbers).
static func crate_report(pieces: Array, lane: StringName, state: GradeState) -> Dictionary:
    var base: float = state.def.product.base_value
    var payout := 0.0
    var fit := 0
    for p: PieceState in pieces:
        var value: float = Economy.report([p], base).payout
        if lane == PREMIUM:
            if fits_premium(p, state):
                fit += 1
                value *= GradeRules.value(state, &"premium_mult", 1.6)
            else:
                value *= GradeRules.value(state, &"misfit_mult", 0.6)
        else:
            fit += 1
        payout += value
    var part := pieces.size() < crate_capacity(state)
    if part:
        payout *= 1.0 - GradeRules.value(state, &"part_penalty", 0.2)
    return {"containers": pieces.size(), "grade": lane, "fit": fit,
        "misfit": pieces.size() - fit, "part": part, "payout": maxf(0.0, payout)}

## The Cleaning lane: contamination only, never quality (level-2-hall.md).
static func clean(piece: PieceState, state: GradeState) -> void:
    piece.contamination = maxf(0.0, piece.contamination - GradeRules.value(state, &"clean_amount", 0.3))

## Containers per minute arriving from all habitats.
static func inflow(state: GradeState) -> float:
    return GradeRules.inflow(state) * GradeRules.value(state, &"habitats", 1.0)

## What the automatic scanner reads: the true quality and contamination plus noise
## of up to ±scan_noise (a manual scan reads exactly — the manual-action bonus).
static func auto_read(piece: PieceState, state: GradeState, rng: RandomNumberGenerator) -> Vector2:
    var n := GradeRules.value(state, &"scan_noise", 0.12)
    return Vector2(clampf(piece.quality + rng.randf_range(-n, n), 0.0, 1.0),
        clampf(piece.contamination + rng.randf_range(-n, n), 0.0, 1.0))

## The automatic classifier's lane for a reading (x = quality, y = contamination):
## fits go Premium, good-but-dirty go to Cleaning, the rest Standard.
static func auto_lane(reading: Vector2, state: GradeState) -> StringName:
    if reading.x < GradeRules.value(state, &"premium_q", 0.55):
        return STANDARD
    if reading.y <= GradeRules.value(state, &"premium_c", 0.3):
        return PREMIUM
    return CLEANING

## Is an automatic reading too close to a Premium threshold to trust? (PATCH's rescan)
static func doubtful(reading: Vector2, state: GradeState) -> bool:
    var n := GradeRules.value(state, &"scan_noise", 0.12)
    return absf(reading.x - GradeRules.value(state, &"premium_q", 0.55)) < n \
        or absf(reading.y - GradeRules.value(state, &"premium_c", 0.3)) < n

## A pulled DISPATCH pays a speed bonus over auto-dispatch once auto-dispatch exists.
static func dispatch_payout(payout: float, manual: bool, state: GradeState) -> float:
    if manual and GradeRules.has(state, &"auto_dispatch"):
        return payout * (1.0 + GradeRules.value(state, &"manual_bonus", 0.1))
    return payout

## PATCH's diagnostics: where the flow is stuck right now. `snap` holds belt (units
## waiting), buffer, jammed, cleaning (containers queued or in the wash) and
## crates_blocked (a crate full or sealed, waiting for DISPATCH).
static func bottleneck(snap: Dictionary) -> StringName:
    if snap.jammed:
        return &"jam"
    if snap.crates_blocked:
        return &"dispatch"
    if snap.cleaning >= 2:
        return &"cleaning"
    if snap.belt >= snap.buffer - 1:
        return &"inspection"
    if snap.belt <= 1:
        return &"inflow"
    return &"none"
