extends RefCounted
## RoomNav: right is N->E->S->W, left is N->W->S->E; missing rooms are skipped.

func run(t: Callable) -> void:
    var N := GameEnums.Compass.N
    var E := GameEnums.Compass.E
    var S := GameEnums.Compass.S
    var W := GameEnums.Compass.W
    var three := [N, E, W]
    t.call(RoomNav.next(N, 1, three) == E and RoomNav.next(E, 1, three) == W and RoomNav.next(W, 1, three) == N,
        "right with no S: N -> E -> W -> N")
    t.call(RoomNav.next(N, -1, three) == W and RoomNav.next(W, -1, three) == E and RoomNav.next(E, -1, three) == N,
        "left with no S: N -> W -> E -> N")
    t.call(RoomNav.next(E, 1, [N, E, S, W]) == S, "S is used when present")
    t.call(RoomNav.next(N, 1, [N]) == N, "a lone room stays put")
