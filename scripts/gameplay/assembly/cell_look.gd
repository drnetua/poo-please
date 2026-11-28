class_name CellLook
extends RefCounted
## How one Energy Cell looks wherever it stands (rack, tester, frame, hand): a small
## cylinder, white until tested, then tinted by class (C gray, B blue, A gold) with its
## charge on a tag; a deep-checked cell's tag says OK or DEFECT (red). With `pick` it
## gets an Area3D named "Pick" so a click finds it (the node's name is its index).

const RADIUS := 0.018
const HEIGHT := 0.07
const UNTESTED := Color(0.88, 0.9, 0.93)
const COLORS := [Color(0.55, 0.56, 0.58), Color(0.3, 0.55, 0.95), Color(0.95, 0.8, 0.25)]   ## C, B, A
const DEFECT := Color(0.9, 0.2, 0.15)

static func make(cell: Dictionary, name: String, pick: bool = false) -> Node3D:
    var root := Node3D.new()
    root.name = name
    var m := MeshInstance3D.new()
    var mesh := CylinderMesh.new()
    mesh.top_radius = RADIUS
    mesh.bottom_radius = RADIUS
    mesh.height = HEIGHT
    m.mesh = mesh
    m.position.y = HEIGHT / 2.0
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color(cell)
    m.material_override = mat
    root.add_child(m)
    var tag := tag_text(cell)
    if tag != "":
        var l := Label3D.new()
        l.text = tag
        l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
        l.pixel_size = 0.0009
        l.font_size = 22
        l.outline_size = 4
        l.modulate = DEFECT if cell.checked and cell.defect else Color(1, 1, 1)
        l.position.y = HEIGHT + 0.02
        root.add_child(l)
    if pick:
        var a := Area3D.new()
        a.name = "Pick"
        var shape := CollisionShape3D.new()
        var box := BoxShape3D.new()
        box.size = Vector3(RADIUS * 2.6, HEIGHT * 1.3, RADIUS * 2.6)
        shape.shape = box
        shape.position.y = HEIGHT / 2.0
        a.add_child(shape)
        root.add_child(a)
    return root

static func color(cell: Dictionary) -> Color:
    if cell.checked and cell.defect:
        return DEFECT
    return COLORS[cell.cls] if cell.tested else UNTESTED

static func tag_text(cell: Dictionary) -> String:
    if not cell.tested:
        return ""
    if cell.checked:
        return "DEFECT" if cell.defect else "%d OK" % roundi(cell.charge)
    return str(roundi(cell.charge))
