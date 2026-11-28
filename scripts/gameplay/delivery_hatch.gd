extends Node3D
## The delivery hatch under the shop CRT (room W). A hand tool rattles down the tube,
## the flap opens and the item waits in the slot; click it to take it (the purchase
## lands then). Children: "Flap" (Node3D, hinged) and "Item" (MeshInstance3D with an
## Area3D), hidden until something is delivered.

signal taken(step: UpgradeDef)

const FLAP_OPEN_DEG := -80.0  ## About Z: the top-hinged flap swings in, out of the way.
const TIME := 0.25

var _step: UpgradeDef

func setup(_gameplay: Node) -> void:
    $Item.visible = false

func waiting() -> UpgradeDef:
    return _step

## Open the flap with this step's item in the slot.
func present(step: UpgradeDef) -> void:
    _step = step
    Sound.play(&"hatch")
    create_tween().tween_property($Flap, "rotation_degrees:z", FLAP_OPEN_DEG, TIME)
    $Item.visible = true

func on_press(_collider: Node, _point: Vector3) -> void:
    take()

func take() -> bool:
    if _step == null:
        return false
    var step := _step
    _step = null
    $Item.visible = false
    Highlight.set_on($Item, false)
    Sound.play(&"hatch")
    create_tween().tween_property($Flap, "rotation_degrees:z", 0.0, TIME)
    taken.emit(step)
    return true

func set_hover(on: bool, _collider: Node) -> void:
    Highlight.set_on($Item, on and _step != null)
