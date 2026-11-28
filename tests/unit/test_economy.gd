extends RefCounted
## Economy payout and hand-in (paid only on hand-in, glossary rule 3).

func run(t: Callable) -> void:
    var product := ProductDef.new()
    product.base_value = 10.0
    var def := GradeDef.new()
    def.product = product
    var s := GradeState.new(def)
    s.stock = 5.0
    t.call(is_equal_approx(Economy.handin_payout(s, 1.0, 0.0), 50.0), "full quality -> 50")
    t.call(is_equal_approx(Economy.handin_payout(s, 1.0, 0.2), 40.0), "20% contamination -> 40")
    var pay := Economy.hand_in(s, 1.0, 0.0)
    t.call(is_equal_approx(pay, 50.0), "hand_in returns payout")
    t.call(is_equal_approx(s.tokens, 50.0), "tokens credited")
    t.call(s.stock == 0.0, "stock cleared after hand-in")
