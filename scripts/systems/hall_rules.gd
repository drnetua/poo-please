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
