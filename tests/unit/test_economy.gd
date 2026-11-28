extends RefCounted
## Economy: per-piece payout report (M1.5) and hand-in (paid only on hand-in, rule 3).

func _piece(q: float, c: float, v: float = 1.0) -> PieceState:
    var p := PieceState.new()
    p.quality = q
    p.contamination = c
    p.volume = v
    return p

func run(t: Callable) -> void:
    var clean := Economy.report([_piece(1.0, 0.0), _piece(0.5, 0.0, 2.0)], 10.0)
    t.call(clean.samples == 2 and is_equal_approx(clean.payout, 20.0), "value = base * volume * quality")
    t.call(is_equal_approx(clean.quality, 0.75), "report quality is the mean")
    var dirty := Economy.report([_piece(1.0, 0.2)], 10.0)
    t.call(is_equal_approx(dirty.penalty, 2.0) and is_equal_approx(dirty.payout, 8.0), "contamination is a penalty")
    var empty := Economy.report([], 10.0)
    t.call(empty.samples == 0 and empty.payout == 0.0 and empty.quality == 0.0, "empty box pays nothing")

    var product := ProductDef.new()
    product.base_value = 10.0
    var def := GradeDef.new()
    def.product = product
    var s := GradeState.new(def)
    s.box.append(_piece(1.0, 0.0))
    s.box.append(_piece(1.0, 0.5))
    var r := Economy.hand_in_box(s)
    t.call(is_equal_approx(r.payout, 15.0) and is_equal_approx(s.tokens, 15.0), "hand-in credits the payout")
    t.call(s.box.is_empty() and s.stock == 0, "box emptied after hand-in")
