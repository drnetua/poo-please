class_name RoomNav
extends RefCounted
## Turn order between rooms (glossary rule 5): right is N->E->S->W, left is N->W->S->E.
## Rooms the grade lacks are skipped.

const RIGHT := [GameEnums.Compass.N, GameEnums.Compass.E, GameEnums.Compass.S, GameEnums.Compass.W]

## `dir` is +1 (right) or -1 (left); `sides` are the compass sides present.
static func next(current: int, dir: int, sides: Array) -> int:
    var i := RIGHT.find(current)
    for _n in RIGHT.size():
        i = posmod(i + dir, RIGHT.size())
        if RIGHT[i] in sides:
            return RIGHT[i]
    return current

static func sides_of(def: GradeDef) -> Array:
    return def.rooms.map(func(r: RoomDef) -> int: return r.side)
