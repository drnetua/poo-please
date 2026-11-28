extends Node3D
## The battery frame (room N, level-4-assembly.md): one line of frame_slots slots
## (4 → 8 → 16 → 32), cells one after another. Click a slot with a tested cell in hand
## to place it (a filled slot swaps); with an empty hand, to lift its cell. The
## balance gauge's needle stands at center when the cells are even and swings out with
## the spread; the visor shows CAPACITY · STABILITY · CLASS. Locked (and empty-looking)
## while the battery is at the stand in E. The charge matcher ("matcher"): a click on an
## empty slot with an empty hand fills it with the tested rack cell nearest the line's
## charge. A long frame packs its slots closer (and smaller) to stay on the bench.
## Children: "Slots" (built here), "Gauge/Needle".

const STEP := 0.07
const SPAN := 0.76   ## The most bench the line may take, metres.
const NEEDLE_MAX := 80.0   ## Degrees at a stability of 0.5 or less.

var _g: Node
var _shown := -1

func setup(gameplay: Node) -> void:
    _g = gameplay
    add_to_group("battery_frame")
    add_to_group("status_lines")

func on_press(collider: Node, _point: Vector3) -> void:
    if collider.name != "Pick" or _g.shift.stand != &"":
        _wobble()
        return
    var i := collider.get_parent().name.to_int()
    var carry := get_tree().get_first_node_in_group("carry")
    var old: Dictionary = _g.shift.frame[i]
    if carry.holding():
        if not _g.shift.held.tested:
            _g.flow.say(tr("UI_CELL_UNTESTED"))
            _wobble()
            return
        _g.shift.frame[i] = carry.give()
        Sound.play(&"click_test")
        if not old.is_empty():
            carry.take(old)
    elif not old.is_empty():
        _g.shift.frame[i] = {}
        carry.take(old)
    elif GradeRules.has(_g.shift, &"matcher"):
        var pick := AssemblyRules.match_pick(_g.shift.frame, _g.shift.cells)
        if pick < 0:
            _wobble()
            return
        _g.shift.frame[i] = _g.shift.cells.pop_at(pick)
        Sound.play(&"click_test")

func status_lines() -> Array[String]:
    var out: Array[String] = []
    var f: Array = _g.shift.frame
    if _g.shift.stand == &"" and not AssemblyRules.cells_in(f).is_empty():
        out.append(tr("UI_BATTERY").format({"capacity": roundi(AssemblyRules.capacity(f)),
            "stability": roundi(AssemblyRules.stability(f) * 100.0),
            "class": AssemblyRules.CLASSES[AssemblyRules.battery_class(f, _g.shift)]}))
    return out

func set_hover(on: bool, _collider: Node) -> void:
    Highlight.set_on($Slots, on)

func _process(_delta: float) -> void:
    if _g == null:
        return
    var f: Array = _g.shift.frame
    while f.size() < AssemblyRules.frame_slots(_g.shift):   # a bigger frame was bought
        f.append({})
    var spread := 1.0 - AssemblyRules.stability(f) if AssemblyRules.cells_in(f).size() > 1 else 0.0
    $Gauge/Needle.rotation_degrees.z = -clampf(spread * 2.0, 0.0, 1.0) * NEEDLE_MAX
    $Slots.visible = _g.shift.stand == &""
    var sig := [f, _g.shift.stand].hash()
    if sig != _shown:
        _shown = sig
        _build()

func _build() -> void:
    for c in $Slots.get_children():
        $Slots.remove_child(c)   # free the names now: a slot's name is its index
        c.queue_free()
    var f: Array = _g.shift.frame
    var step := minf(STEP, SPAN / f.size())
    for i in f.size():
        var n := CellLook.make(f[i], str(i), true) if not f[i].is_empty() else _empty_slot(str(i))
        n.position.x = (i - (f.size() - 1) / 2.0) * step
        n.scale = Vector3.ONE * minf(1.0, step / 0.05)
        $Slots.add_child(n)

## An empty slot: a dark socket with the same click area as a cell.
func _empty_slot(name: String) -> Node3D:
    var n := CellLook.make({"charge": 0.0, "cls": 0, "defect": false, "tested": false, "checked": false}, name, true)
    var m: MeshInstance3D = n.get_child(0)
    m.scale = Vector3(1.0, 0.15, 1.0)
    m.position.y = 0.005
    m.material_override.albedo_color = Color(0.15, 0.16, 0.18)
    return n

func _wobble() -> void:
    var tw := create_tween()
    tw.tween_property(self, "rotation_degrees:y", 2.0, 0.05)
    tw.tween_property(self, "rotation_degrees:y", 0.0, 0.08)
