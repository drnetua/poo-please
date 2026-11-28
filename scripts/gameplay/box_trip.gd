class_name BoxTrip
extends RefCounted
## Where the collection box is on its way to the Collector (level-1-room.md, hand-in):
## HOME at N -> RAISED into view at E -> INSERTED in the hatch -> RETURNING (empty)
## -> HOME. Pure, so the rules unit-test: the lever works only when INSERTED.

enum State { HOME, RAISED, INSERTED, RETURNING }

var state: State = State.HOME

func away() -> bool:
    return state != State.HOME

func can_raise(has_pieces: bool) -> bool:
    return state == State.HOME and has_pieces

func raise() -> bool:
    return _go(State.HOME, State.RAISED)

func insert() -> bool:
    return _go(State.RAISED, State.INSERTED)

func can_pull() -> bool:
    return state == State.INSERTED

## Turned away before inserting, or the machine gave the box back.
func send_home() -> bool:
    if state == State.RAISED or state == State.INSERTED:
        state = State.RETURNING
        return true
    return false

func arrive() -> bool:
    return _go(State.RETURNING, State.HOME)

func _go(from: State, to: State) -> bool:
    if state != from:
        return false
    state = to
    return true
