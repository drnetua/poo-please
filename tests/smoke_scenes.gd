extends SceneTree
## Loads every .tscn under res:// (skipping .godot and addons) to catch broken
## scenes in CI. Exits non-zero on the first failure. Run:
##   godot --headless -s res://tests/smoke_scenes.gd

func _init() -> void:
    var failed := 0
    for path in _all_scenes("res://"):
        var ps: PackedScene = load(path)
        if ps == null:
            printerr("FAILED to load %s" % path)
            failed += 1
        else:
            print("ok %s" % path)
    quit(1 if failed > 0 else 0)

func _all_scenes(root: String) -> Array:
    var out := []
    var dir := DirAccess.open(root)
    if dir == null:
        return out
    dir.list_dir_begin()
    var name := dir.get_next()
    while name != "":
        if name != "." and name != "..":
            var p := root.path_join(name)
            if dir.current_is_dir():
                if name != ".godot" and name != "addons":
                    out.append_array(_all_scenes(p))
            elif name.ends_with(".tscn"):
                out.append(p)
        name = dir.get_next()
    dir.list_dir_end()
    return out
