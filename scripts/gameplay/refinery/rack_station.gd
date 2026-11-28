extends Node3D
## The rack and DISPATCH (room E, level-3-plant.md): pressed cells stand on the rack.
## Click the rack to seal it — the M3.5 manifest shows (DESTINATION: HARBOR) — then
## pull the DISPATCH lever: the rack goes into the cargo hatch, tokens are paid
## (RefineryRules.rack_report, part-full at a penalty), an empty rack takes its place.
## With "auto_dispatch" a rack that is full (or can't take the next cartridge) seals and
## goes by itself after AUTO_DELAY; pulling the lever by hand pays a speed bonus. The
## first rack of LARGE or more cells fires "large_dispatch" (PATCH 3.6).
## Children: "Rack" (Area3D), "Cells" (cell meshes are added here), "Lid", "Lever".

const LEVER_ANGLE := 50.0
const AUTO_DELAY := 2.0
const LARGE := 12
const CELL := 0.05
const COLORS := [Color(0.55, 0.56, 0.58), Color(0.3, 0.55, 0.95), Color(0.95, 0.8, 0.25)]   ## C, B, A

var busy := false
var _g: Node
var _shown: Array[int] = []
var _auto_t := 0.0

func setup(gameplay: Node) -> void:
    _g = gameplay
    add_to_group("rack_station")
    add_to_group("machines")

func on_press(collider: Node, _point: Vector3) -> void:
    var part := collider.get_parent()
    if part.name == "Lever":
        dispatch(true)
    elif part.name == "Rack":
        seal()

func seal() -> bool:
    if _g.shift.sealed.has(&"rack") or _g.shift.rack.is_empty():
        return false
    _g.shift.sealed[&"rack"] = true
    Sound.play(&"hatch")
    var r := RefineryRules.rack_report(_g.shift.rack, _g.shift)
    _g.visor.show_message(tr("MGMT_3_5").format({"cells": r.cells, "class": r["class"]}))
    return true

## Pull DISPATCH: false when refused (busy, or the rack is not sealed).
func dispatch(manual: bool = false) -> bool:
    if busy or _g.flow.locked or not _g.shift.sealed.has(&"rack"):
        _lever(8.0)
        return false
    busy = true
    Sound.play(&"lever")
    Sound.play(&"rumble")
    if _g.rig.current == GameEnums.Compass.E:
        _g.rig.shake(1.0)
    _lever(LEVER_ANGLE)
    get_tree().create_timer(GradeRules.value(_g.shift, &"dispatch_time", 1.5)).timeout.connect(_finish.bind(manual))
    return true

func _finish(manual: bool) -> void:
    var r := RefineryRules.rack_report(_g.shift.rack, _g.shift)
    r.payout = GradeRules.manual_payout(r.payout, manual, _g.shift)
    r.manual = manual
    _g.shift.tokens += r.payout
    _g.shift.rack.clear()
    _g.shift.sealed.erase(&"rack")
    _g.shift.dispatches += 1
    Sound.play(&"hatch")
    busy = false
    _g.flow.on_dispatch(r)
    if r.cells >= LARGE:
        _g.flow.event("large_dispatch")

func set_hover(on: bool, collider: Node) -> void:
    for n in [$Lever, $Rack]:
        Highlight.set_on(n, false)
    if on and collider != null:
        Highlight.set_on(collider.get_parent(), true)

func _process(delta: float) -> void:
    if _g == null:
        return
    _auto(delta)
    $Lid.visible = _g.shift.sealed.has(&"rack")
    if _shown != _g.shift.rack:
        _shown = _g.shift.rack.duplicate()
        _build()

func _auto(delta: float) -> void:
    if not GradeRules.has(_g.shift, &"auto_dispatch") or busy or _g.flow.locked or _g.shift.rack.is_empty():
        _auto_t = 0.0
        return
    var full: bool = _g.shift.rack.size() >= RefineryRules.rack_capacity(_g.shift) \
        or not get_tree().get_first_node_in_group("cell_line").fits()
    _auto_t = _auto_t + delta if full or _g.shift.sealed.has(&"rack") else 0.0
    if _auto_t >= AUTO_DELAY:
        _auto_t = 0.0
        seal()
        dispatch(false)

## One small cylinder per cell, coloured by class, in rows of four.
func _build() -> void:
    for c in $Cells.get_children():
        c.queue_free()
    for i in _shown.size():
        var m := MeshInstance3D.new()
        m.mesh = CylinderMesh.new()
        m.mesh.top_radius = CELL * 0.4
        m.mesh.bottom_radius = CELL * 0.4
        m.mesh.height = CELL * 1.6
        var mat := StandardMaterial3D.new()
        mat.albedo_color = COLORS[_shown[i]]
        m.material_override = mat
        m.position = Vector3(0.0, (i / 4) * CELL * 1.8, (i % 4 - 1.5) * CELL * 1.2)
        $Cells.add_child(m)

func _lever(angle: float) -> void:
    var tw := create_tween()
    tw.tween_property($Lever, "rotation_degrees:z", angle, 0.15)
    tw.tween_property($Lever, "rotation_degrees:z", 0.0, 0.4)
