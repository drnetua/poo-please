extends RefCounted
## The three-piece dark-circle secret (mvp.md): dedup, and complete at three.

func run(t: Callable) -> void:
    var p := ProfileState.new()
    p.found_secret(&"p1")
    p.found_secret(&"p1")
    t.call(p.secret_pieces.size() == 1, "duplicate piece ignored")
    t.call(not p.secret_complete(), "one piece is not complete")
    p.found_secret(&"p2")
    p.found_secret(&"p3")
    t.call(p.secret_complete(), "three pieces complete the secret")
