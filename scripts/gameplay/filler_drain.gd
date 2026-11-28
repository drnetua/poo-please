extends Node3D
## Filler replacement (level-1-room.md, "the first crack: the room is a mechanism"),
## child of the Tray: rows of holes appear in the floor, the old litter drains away,
## shutters click, the holes close and new filler pours in from above in its colour.
## Pieces stay where they are (open question; default). Clears the sand marks.

const ROWS := 4
const COLS := 8
const HOLE_RADIUS := 0.012

var playing := false

func play(new_color: Color) -> void:
    playing = true
    var tray: Node3D = get_parent()
    var sand: MeshInstance3D = tray.sand
    var holes := _holes(tray)
    Sound.play(&"shutters")
    var tw := create_tween()
    for h in holes:
        tw.parallel().tween_property(h, "scale", Vector3.ONE, 0.3)
    tw.tween_property(sand, "position:y", sand.position.y - 0.02, 1.0)
    tw.tween_callback(func() -> void:
        Sound.play(&"shutters")
        tray.get_node("SandMarks").clear())
    for h in holes:
        tw.parallel().tween_property(h, "scale", Vector3(0.01, 1, 0.01), 0.3)
    tw.tween_callback(func() -> void:
        for h in holes:
            h.queue_free()
        sand.mesh.material.albedo_color = new_color
        _pour(tray, new_color))
    tw.tween_property(sand, "position:y", sand.position.y, 0.8)
    tw.tween_callback(func() -> void: playing = false)

func _holes(tray: Node3D) -> Array[MeshInstance3D]:
    var out: Array[MeshInstance3D] = []
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.08, 0.07, 0.06)
    for r in ROWS:
        for c in COLS:
            var h := MeshInstance3D.new()
            var disc := CylinderMesh.new()
            disc.top_radius = HOLE_RADIUS
            disc.bottom_radius = HOLE_RADIUS
            disc.height = 0.003
            disc.material = mat
            h.mesh = disc
            h.scale = Vector3(0.01, 1, 0.01)
            h.position = Vector3((c + 0.5) / COLS - 0.5, 0, (r + 0.5) / ROWS - 0.5) \
                * Vector3(tray.size.x, 0, tray.size.y) + Vector3(0, tray.SAND_TOP + 0.002, 0)
            add_child(h)
            out.append(h)
    return out

func _pour(tray: Node3D, color: Color) -> void:
    var p := CPUParticles3D.new()
    p.one_shot = true
    p.amount = 90
    p.lifetime = 0.8
    p.explosiveness = 0.3
    p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
    p.emission_box_extents = Vector3(tray.size.x / 2, 0.01, tray.size.y / 2)
    p.direction = Vector3.DOWN
    p.gravity = Vector3(0, -4.0, 0)
    p.scale_amount_min = 0.006
    p.scale_amount_max = 0.01
    var m := SphereMesh.new()
    m.radius = 1.0
    m.height = 2.0
    p.mesh = m
    p.color = color
    p.position = Vector3(0, 0.5, 0)
    add_child(p)
    p.emitting = true
    get_tree().create_timer(2.0).timeout.connect(p.queue_free)
