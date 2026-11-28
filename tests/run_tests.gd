extends SceneTree
## Headless test runner. Discovers tests/unit/test_*.gd (each a RefCounted with
## `func run(t: Callable)`), runs them, exits non-zero on any failure so CI can gate.
## Run: godot --headless -s res://tests/run_tests.gd

var _failures := 0

func _init() -> void:
    var t := func(ok: bool, label: String) -> void:
        if ok:
            print("  ok   - %s" % label)
        else:
            _failures += 1
            printerr("  FAIL - %s" % label)
    for path in _discover():
        var script: GDScript = load(path)
        if script == null:
            continue
        print("# %s" % path.get_file())
        var inst: Object = script.new()
        if inst.has_method("run"):
            inst.run(t)
    if _failures > 0:
        push_error("%d check(s) failed" % _failures)
        quit(1)
    else:
        print("All tests passed.")
        quit(0)

func _discover() -> Array:
    var out := []
    var dir := DirAccess.open("res://tests/unit")
    if dir == null:
        return out
    for f in dir.get_files():
        if f.begins_with("test_") and f.ends_with(".gd"):
            out.append("res://tests/unit/%s" % f)
    out.sort()
    return out
