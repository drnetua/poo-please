class_name Economy
extends RefCounted
## Pure payout maths. All coefficients come from data (ProductDef / GradeDef),
## never literals here, so balance tuning never touches code (glossary rule 20).

## Tokens for the current stock at a given aggregate quality and contamination (0..1).
static func handin_payout(state: GradeState, quality: float, contamination: float) -> float:
    if state == null or state.def == null or state.def.product == null:
        return 0.0
    var gross := state.stock * state.def.product.base_value * clampf(quality, 0.0, 1.0)
    var penalty := gross * clampf(contamination, 0.0, 1.0)
    return maxf(0.0, gross - penalty)

## Hand in: pay out, clear the stock, return the tokens paid (paid only here, rule 3).
static func hand_in(state: GradeState, quality: float, contamination: float) -> float:
    var pay := handin_payout(state, quality, contamination)
    state.tokens += pay
    state.stock = 0.0
    return pay
