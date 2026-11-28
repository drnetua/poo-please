class_name ScoopPick
extends RefCounted
## Which pieces one scoop dig takes: those within `radius` of the dig point,
## nearest first, at most `cap`. Positions are compared on the tray plane (x, z).

static func pick(positions: Array, center: Vector3, radius: float, cap: int) -> Array[int]:
    var near: Array = []
    for i in positions.size():
        var p: Vector3 = positions[i]
        var d := Vector2(p.x - center.x, p.z - center.z).length()
        if d <= radius:
            near.append([d, i])
    near.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
    var out: Array[int] = []
    for n in near.slice(0, maxi(cap, 0)):
        out.append(n[1])
    return out
