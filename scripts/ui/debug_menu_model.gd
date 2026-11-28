class_name DebugMenuModel
extends RefCounted
## Pure item lists for the Debug Menu (milestone #7). Autoload-free so it unit-tests
## headlessly. Grades without data yet are listed but disabled.

const PLACES := ["Habitat", "Hall", "Refinery", "Assembly Works", "Planet"]

## `exists(path) -> bool` is injected (ResourceLoader.exists in the game).
static func grade_items(exists: Callable) -> Array:
    var out := []
    for i in PLACES.size():
        var n := i + 1
        out.append({"n": n, "label": "%02d %s" % [n, PLACES[i]], "enabled": exists.call(GradeDef.PATH % n)})
    return out

## One {n, key} per cutscene; the label key comes from the CutsceneDef data.
static func cutscene_items() -> Array:
    var out := []
    for n in range(1, CutsceneDef.COUNT + 1):
        var def: CutsceneDef = load(CutsceneDef.PATH % n)
        out.append({"n": n, "key": String(def.title_key) if def else "CUT_%d" % n})
    return out
