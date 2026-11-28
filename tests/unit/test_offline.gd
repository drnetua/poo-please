extends RefCounted
## Offline progress: rate * elapsed, capped, never negative (glossary rule 19).

func run(t: Callable) -> void:
    t.call(is_equal_approx(Offline.progress(2.0, 10.0, 100.0), 20.0), "rate * elapsed")
    t.call(is_equal_approx(Offline.progress(2.0, 1000.0, 50.0), 50.0), "capped at the limit")
    t.call(Offline.progress(-1.0, 10.0, 100.0) == 0.0, "negative rate yields nothing")
