extends RefCounted
## BoxTrip: HOME -> RAISED -> INSERTED -> RETURNING -> HOME; the lever only when inserted.

func run(t: Callable) -> void:
    var b := BoxTrip.new()
    t.call(not b.away() and not b.can_raise(false) and b.can_raise(true), "rises only with pieces in the box")
    t.call(not b.insert() and not b.can_pull(), "no insert or pull while home")
    t.call(b.raise() and b.away() and not b.can_pull(), "raised: away from N, lever still refused")
    t.call(b.insert() and b.can_pull(), "inserted: the lever works")
    t.call(not b.raise(), "cannot rise again mid-trip")
    t.call(b.send_home() and not b.can_pull() and b.away(), "given back: returning")
    t.call(b.arrive() and not b.away(), "home again")
    var c := BoxTrip.new()
    c.raise()
    t.call(c.send_home() and c.arrive() and c.state == BoxTrip.State.HOME, "turning away un-inserted sends it home")
    t.call(not c.arrive() and not c.send_home(), "no stray transitions")
