class_name DisplayModel
extends RefCounted
## Resolution rules for the Display options: the 1280x720 minimum target and the
## list of sizes that fit the screen. Autoload-free so it unit-tests headlessly.

const MIN_SIZE := Vector2i(1280, 720)
const CANDIDATES := [
    Vector2i(1280, 720), Vector2i(1366, 768), Vector2i(1600, 900),
    Vector2i(1920, 1080), Vector2i(2560, 1440), Vector2i(3840, 2160),
]

## Sizes offered on a screen of `screen` pixels, smallest first. The minimum is
## always offered; the screen's native size is added when it meets the minimum.
static func available(screen: Vector2i) -> Array:
    var out: Array = []
    for size in CANDIDATES:
        if size == MIN_SIZE or fits(size, screen):
            out.append(size)
    if fits(MIN_SIZE, screen) and not out.has(screen):
        out.append(screen)
    out.sort_custom(func(a, b): return a.x * a.y < b.x * b.y)
    return out

static func fits(size: Vector2i, bounds: Vector2i) -> bool:
    return size.x <= bounds.x and size.y <= bounds.y

## Largest offered size not bigger than `wanted` (e.g. a saved size on a smaller
## monitor); falls back to the minimum. `options` must be sorted ascending.
static func pick(wanted: Vector2i, options: Array) -> Vector2i:
    var best := MIN_SIZE
    for size in options:
        if fits(size, wanted):
            best = size
    return best

static func label(size: Vector2i) -> String:
    return "%d × %d" % [size.x, size.y]
