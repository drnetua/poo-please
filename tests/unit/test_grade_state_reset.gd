extends RefCounted
## A fresh shift starts from zero (glossary rule 1).

func run(t: Callable) -> void:
    var s := GradeState.new()
    t.call(s.tokens == 0.0, "tokens start at zero")
    t.call(s.stock == 0.0, "stock starts at zero")
    t.call(s.bought.is_empty(), "nothing bought yet")
    t.call(not s.visor_on, "no HUD before the visor")
