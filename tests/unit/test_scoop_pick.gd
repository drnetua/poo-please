extends RefCounted
## ScoopPick: pieces within the radius of the dig point, nearest first, up to the cap.

func run(t: Callable) -> void:
    var pts := [Vector3(0.0, 0.0, 0.0), Vector3(0.05, 0.0, 0.0), Vector3(0.02, 0.5, 0.0), Vector3(0.3, 0.0, 0.0)]
    var at := Vector3(0.01, 0.0, 0.0)
    t.call(ScoopPick.pick(pts, at, 0.1, 10) == [0, 2, 1], "within radius, nearest first, height ignored")
    t.call(ScoopPick.pick(pts, at, 0.1, 2) == [0, 2], "capped")
    t.call(ScoopPick.pick(pts, Vector3(2, 0, 2), 0.1, 5).is_empty(), "nothing near: empty dig")
    t.call(ScoopPick.pick(pts, at, 0.1, 0).is_empty(), "no capacity: nothing")
