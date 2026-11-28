extends Node3D
## The cell line at E (level-3-plant.md: cartridge → stabilizer → press → rack). The
## oldest waiting cartridge (GradeState.cartridges) is worked in order:
## - click the stabilizer: it stabilizes for stabilize_time (marked "stable");
## - click the press: the stable cartridge becomes cells of one class by purity
##   (RefineryRules.cells) on the rack, refused while the rack is sealed or too full.
## With "auto_transfer" both happen by themselves. The first cell fires "first_cell".
## Children: "Stabilizer" and "Press" (each with an
## Area3D and a "Lamp"), "Waiting" (cartridge meshes, one per waiting cartridge).

var busy_stabilizing := false
var _g: Node

func setup(gameplay: Node) -> void:
    _g = gameplay
    add_to_group("cell_line")

func on_press(collider: Node, _point: Vector3) -> void:
    var part := collider.get_parent()
    if part.name == "Stabilizer":
        stabilize()
    elif part.name == "Press":
        press()

## Start stabilizing the oldest cartridge (false when there is nothing to do).
func stabilize(quiet: bool = false) -> bool:
    var c: Array = _g.shift.cartridges
    if busy_stabilizing or c.is_empty() or c[0].get("stable", false):
        if not quiet:
            _wobble($Stabilizer)
        return false
    busy_stabilizing = true
    Sound.play(&"rumble")
    get_tree().create_timer(GradeRules.value(_g.shift, &"stabilize_time", 3.0)).timeout.connect(func() -> void:
        if not _g.shift.cartridges.is_empty():
            _g.shift.cartridges[0]["stable"] = true
        busy_stabilizing = false)
    return true

## Press the stable cartridge into cells on the rack.
func press(quiet: bool = false) -> bool:
    var c: Array = _g.shift.cartridges
    if c.is_empty() or not c[0].get("stable", false) or _g.shift.sealed.has(&"rack") or not fits():
        if not quiet:
            _wobble($Press)
        return false
    var made := RefineryRules.cells(c[0], _g.shift)
    c.pop_front()
    for i in made.count:
        _g.shift.rack.append(made["class"])
    Sound.play(&"press")
    var tw := create_tween()
    tw.tween_property($Press/Head, "position:y", $Press/Head.position.y - 0.08, 0.1)
    tw.tween_property($Press/Head, "position:y", $Press/Head.position.y, 0.25)
    EventLog.log_event("press", made)
    _g.flow.event("first_cell")
    return true

## Does the next cartridge's output fit on the rack?
func fits() -> bool:
    var c: Array = _g.shift.cartridges
    return c.is_empty() or _g.shift.rack.size() + RefineryRules.cells(c[0], _g.shift).count <= RefineryRules.rack_capacity(_g.shift)

func set_hover(on: bool, collider: Node) -> void:
    for n in [$Stabilizer, $Press]:
        Highlight.set_on(n, false)
    if on and collider != null:
        Highlight.set_on(collider.get_parent(), true)

func _process(_delta: float) -> void:
    if _g == null:
        return
    var waiting := $Waiting.get_children()
    for i in waiting.size():
        waiting[i].visible = i < _g.shift.cartridges.size()
    var c: Array = _g.shift.cartridges
    $Stabilizer/Lamp.visible = busy_stabilizing
    $Press/Lamp.visible = not c.is_empty() and c[0].get("stable", false)
    if GradeRules.has(_g.shift, &"auto_transfer") and not _g.flow.locked:
        if not press(true):
            stabilize(true)

func _wobble(n: Node3D) -> void:
    var tw := create_tween()
    tw.tween_property(n, "rotation_degrees:y", 4.0, 0.05)
    tw.tween_property(n, "rotation_degrees:y", 0.0, 0.08)
