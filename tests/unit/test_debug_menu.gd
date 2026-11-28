extends RefCounted
## DebugMenuModel: grade items (labels, data-gated enable), cutscene items from data.

func run(t: Callable) -> void:
    var only_first := func(path: String) -> bool: return path == GradeDef.PATH % 1
    var grades := DebugMenuModel.grade_items(only_first)
    t.call(grades.size() == 5, "five grades listed")
    t.call(grades.map(func(g): return g.enabled) == [true, false, false, false, false], "only grades with data are enabled")
    t.call(grades[0].label == "01 Habitat" and grades[4].label == "05 Planet", "grade labels")

    var cuts := DebugMenuModel.cutscene_items()
    t.call(cuts.map(func(c): return c.n) == [1, 2, 3, 4, 5, 6, 7], "seven cutscenes in order")
    var csv := FileAccess.get_file_as_string("res://text/dialogue.csv")
    t.call(cuts.all(func(c): return c.key.begins_with("CUT_") and csv.contains("\n" + c.key + ",")),
        "every cutscene key comes from data and has a translation row")
