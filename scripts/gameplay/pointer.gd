extends Node
## The player's only input in a room (room-feel.md): click in the outer 6% of the
## screen to turn (RoomNav order, missing rooms skipped); click anything else to
## press it — the first node up from the hit collider with on_press(collider) gets it.
## Refused (forbidden cursor) while the camera turns, a machine works or flow locks.

const EDGE := 0.06

var _g: Node   ## The Gameplay root.

func setup(gameplay: Node) -> void:
    _g = gameplay

## -1 = left turn zone, +1 = right turn zone, 0 = room.
func edge_dir(pos: Vector2) -> int:
    var w := get_viewport().get_visible_rect().size.x
    if pos.x < w * EDGE:
        return -1
    if pos.x > w * (1.0 - EDGE):
        return 1
    return 0

func _process(_delta: float) -> void:
    if _g == null:
        return
    var dir := edge_dir(get_viewport().get_mouse_position())
    var shape := Input.CURSOR_ARROW
    if dir != 0:
        shape = Input.CURSOR_FORBIDDEN if _g.is_busy() else Input.CURSOR_HSIZE
    Input.set_default_cursor_shape(shape)

func _unhandled_input(event: InputEvent) -> void:
    if _g == null or not event.is_action_pressed("interact"):
        return
    if _g.flow.locked:
        return   # the flow's dialogue takes the click
    var pos: Vector2 = event.position
    var dir := edge_dir(pos)
    if dir != 0:
        turn(dir)
        return
    var hit: Dictionary = _g.pick(pos)
    var node: Node = hit.get("collider")
    var collider := node
    while node != null and not node.has_method("on_press"):
        node = node.get_parent()
    if node != null:
        get_viewport().set_input_as_handled()
        node.on_press(collider)

## Turn one room left (-1) or right (+1); refused while busy.
func turn(dir: int) -> bool:
    if _g.is_busy():
        return false
    var to := RoomNav.next(_g.rig.current, dir, RoomNav.sides_of(_g.shift.def))
    _g.rig.turn(to)
    return true

func _exit_tree() -> void:
    Input.set_default_cursor_shape(Input.CURSOR_ARROW)
