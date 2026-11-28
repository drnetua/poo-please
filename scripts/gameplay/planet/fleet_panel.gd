extends Node3D
## The fleet panel in E (level-5-sheet.md): one lamp per truck ("Trucks") and per ship
## ("Ships"), green when free, amber while out. Lamps are added as Land and Fleet
## steps raise the counts.

const STEP := 0.05
const FREE := Color(0.3, 1.0, 0.5)
const OUT := Color(1.0, 0.6, 0.15)

var _g: Node

func setup(gameplay: Node) -> void:
    _g = gameplay

func _process(_delta: float) -> void:
    if _g == null:
        return
    var s: GradeState = _g.shift
    _row($Trucks, int(GradeRules.value(s, &"trucks", 1.0)), PlanetRules.free_trucks(s))
    _row($Ships, int(GradeRules.value(s, &"ships", 1.0)), PlanetRules.free_ships(s))

func _row(row: Node3D, count: int, free: int) -> void:
    while row.get_child_count() < count:
        var lamp := MeshInstance3D.new()
        var m := SphereMesh.new()
        m.radius = 0.016
        m.height = 0.032
        m.material = StandardMaterial3D.new()
        m.material.emission_enabled = true
        lamp.mesh = m
        lamp.position = Vector3(0, 0, -row.get_child_count() * STEP)
        row.add_child(lamp)
    for i in row.get_child_count():
        var mat: StandardMaterial3D = row.get_child(i).mesh.material
        mat.albedo_color = FREE if i < free else OUT
        mat.emission = mat.albedo_color
