extends RefCounted
## Cleaning: shaking lowers contamination (never below 0); a sustained over-speed
## shake breaks the piece and dirties it again.

func run(t: Callable) -> void:
    var p := PieceState.new()
    p.contamination = 0.5
    var strain := Cleaning.step(p, 2.0, 0.5, 1.0, 0.0)
    t.call(p.contamination < 0.5 and strain == 0.0, "a gentle shake cleans without strain")
    var before := p.contamination
    Cleaning.step(p, 2.0, 0.5, 2.0, 0.0)
    t.call(before - p.contamination > 0.5 - before - 0.0001, "a higher clean rate cleans faster")
    for i in 100:
        Cleaning.step(p, 5.0, 0.1, 1.0, 0.0)
    t.call(p.contamination == 0.0, "contamination is clamped at 0")
    t.call(Cleaning.step(PieceState.new(), 0.0, 0.1, 1.0, 0.0) == 0.0, "no shake, no change")

    var q := PieceState.new()
    q.contamination = 0.4
    var s := 0.0
    var broke := false
    for i in 20:
        s = Cleaning.step(q, Cleaning.BREAK_SPEED * 2.0, 0.05, 1.0, s)
        if s < 0.0:
            broke = true
            break
    t.call(broke, "a sustained hard shake breaks the piece")
    t.call(q.contamination >= Cleaning.BREAK_DIRT - 0.0001, "broken fragments are dirtied")
    var r := PieceState.new()
    var s2 := Cleaning.step(r, Cleaning.BREAK_SPEED * 2.0, 0.1, 1.0, 0.0)
    s2 = Cleaning.step(r, 1.0, 0.1, 1.0, s2)
    t.call(s2 == 0.0, "strain resets when the shake calms down")
