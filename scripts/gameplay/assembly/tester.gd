extends Node3D
## The tester (room N, level-4-assembly.md). Set a cell on the plate: a quick test
## (test_time) shows its CHARGE and CLASS on the visor and tags the cell. Press CHECK
## for the slow deep check (deep_check_time), which reveals a hidden defect, the
## risk the director may take or not. Click the plate with an empty hand to lift the
## cell. A sharper tester (test_accuracy) or PATCH's defect detection shows a defect
## in the quick test already. Each test may break the tester (MachineFault).
## Children: "Plate" and "Check" (each with an Area3D), "Spot" (where the cell
## stands), "Lamp" (lit while working).

var working := false
var _g: Node
var _shown := {}
var _rng := RandomNumberGenerator.new()

func setup(gameplay: Node) -> void:
    _g = gameplay
    add_to_group("machine_tester")
    _rng.randomize()

func down() -> bool:
    var f := get_tree().get_first_node_in_group("fault")
    return f != null and f.is_down(&"tester")

func on_press(collider: Node, _point: Vector3) -> void:
    var part := collider.get_parent()
    if part.name == "Check":
        if not deep_check():
            _wobble(part)
        return
    var carry := get_tree().get_first_node_in_group("carry")
    if working:
        _wobble(part)
    elif carry.holding() and _g.shift.tester.is_empty():
        _g.shift.tester = carry.give()
        Sound.play(&"click_test")
        if _g.shift.tester.tested:
            _show()
        elif down():
            _g.flow.say(tr("UI_FAULT").format({"machine": tr("UI_MACHINE_TESTER")}))
        else:
            _work(GradeRules.value(_g.shift, &"test_time", 1.0), &"tested")
    elif not carry.holding() and not _g.shift.tester.is_empty():
        carry.take(_g.shift.tester)
        _g.shift.tester = {}
        _g.visor.show_readings("")
    else:
        _wobble(part)

## Start the deep check of the tested cell on the plate (false when refused).
func deep_check() -> bool:
    var c: Dictionary = _g.shift.tester
    if working or c.is_empty() or not c.tested or c.checked or down():
        return false
    _work(GradeRules.value(_g.shift, &"deep_check_time", 3.0), &"checked")
    return true

func set_hover(on: bool, collider: Node) -> void:
    for n in [$Plate, $Check]:
        Highlight.set_on(n, false)
    if on and collider != null:
        Highlight.set_on(collider.get_parent(), true)

func _work(seconds: float, mark: StringName) -> void:
    working = true
    get_tree().create_timer(seconds).timeout.connect(func() -> void:
        working = false
        if _g.shift.tester.is_empty():
            return
        _g.shift.tester[mark] = true
        if mark == &"tested" and _g.shift.tester.defect and AssemblyRules.quick_reveals(_g.shift, _rng):
            _g.shift.tester.checked = true
        Sound.play(&"click_test")
        _show()
        get_tree().get_first_node_in_group("fault").maybe_break(&"tester"))

func _show() -> void:
    var c: Dictionary = _g.shift.tester
    var text := tr("UI_CELL").format({"charge": roundi(c.charge), "class": AssemblyRules.CLASSES[c.cls]})
    if c.checked:
        text += " · " + tr("UI_CELL_DEFECT" if c.defect else "UI_CELL_SOUND")
    _g.visor.show_readings(text)

func _process(_delta: float) -> void:
    if _g == null:
        return
    $Lamp.visible = working
    if _shown != _g.shift.tester:
        _shown = _g.shift.tester.duplicate()
        for c in $Spot.get_children():
            c.queue_free()
        if not _shown.is_empty():
            $Spot.add_child(CellLook.make(_shown, "Cell"))

func _wobble(n: Node3D) -> void:
    var tw := create_tween()
    tw.tween_property(n, "rotation_degrees:y", 4.0, 0.05)
    tw.tween_property(n, "rotation_degrees:y", 0.0, 0.08)
