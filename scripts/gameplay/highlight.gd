class_name Highlight
extends RefCounted
## Hover glow (room-feel.md: "hover over a piece and it highlights"): a shared
## additive overlay on every mesh under a node. One look for pieces, the lever, the
## risen box, the hatch item and the crayon drawings.

static var _mat: StandardMaterial3D

static func set_on(node: Node, on: bool) -> void:
    if node == null or not is_instance_valid(node):
        return
    var meshes: Array = node.find_children("*", "MeshInstance3D", true, false)
    if node is MeshInstance3D:
        meshes.append(node)
    for m: MeshInstance3D in meshes:
        m.material_overlay = _material() if on else null

static func _material() -> StandardMaterial3D:
    if _mat == null:
        _mat = StandardMaterial3D.new()
        _mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
        _mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
        _mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
        _mat.albedo_color = Color(1.0, 0.9, 0.5, 0.35)
    return _mat
