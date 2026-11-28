class_name Economy
extends RefCounted
## Pure payout maths. Coefficients come from data (ProductDef), never literals here,
## so balance tuning never touches code (glossary rule 20).
## Per piece: value = base_value * volume * quality; penalty = value * contamination.

## The Collector report (M1.5): samples, mean quality 0..1, penalty and payout in tokens.
static func report(pieces: Array, base_value: float) -> Dictionary:
    var gross := 0.0
    var penalty := 0.0
    var quality := 0.0
    for p: PieceState in pieces:
        var value := base_value * p.volume * p.quality
        gross += value
        penalty += value * p.contamination
        quality += p.quality
    return {
        "samples": pieces.size(),
        "quality": quality / pieces.size() if pieces.size() > 0 else 0.0,
        "penalty": penalty,
        "payout": maxf(0.0, gross - penalty),
    }

## Hand in the box: pay out, empty it, return the report (tokens paid only here, rule 3).
static func hand_in_box(state: GradeState) -> Dictionary:
    var r := report(state.box, state.def.product.base_value)
    state.tokens += r.payout
    state.box.clear()
    return r
