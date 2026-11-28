extends Node
## The player's only input in a room (room-feel.md): click in the outer 6% of the
## screen to turn (RoomNav order, missing rooms skipped); click anything else to
## press it — the first node up from the hit collider with on_press(collider, point)
## gets it. With a scoop equipped at N the scoop is the pointer, so the cursor hides
## (turn and forbidden cursors still show in the edge zones).
## Refused (forbidden cursor) while the camera turns, a machine works or flow locks.

const EDGE := 0.06

var _g: Node   ## The Gameplay root.
var pos := Vector2.ZERO   ## Last pointer position from input events (the one place to read it).
var turning := false      ## Leaning out before a turn.
var _hovered: Node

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

func _input(event: InputEvent) -> void:
    if event is InputEventMouse:
        pos = event.position

func _process(_delta: float) -> void:
    if _g == null:
        return
    var dir := edge_dir(pos)
    var shape := Input.CURSOR_ARROW
    if dir != 0:
        shape = Input.CURSOR_FORBIDDEN if _g.is_busy() else Input.CURSOR_HSIZE
    Input.set_default_cursor_shape(shape)
    var scoop_pointer: bool = dir == 0 and _g.rig.current == GameEnums.Compass.N \
        and not _g.rig.busy and GradeRules.scoop_capacity(_g.shift) > 0
    var mode := Input.MOUSE_MODE_HIDDEN if scoop_pointer else Input.MOUSE_MODE_VISIBLE
    if Input.mouse_mode != mode:
        Input.mouse_mode = mode
    _hover(dir)

## Highlight whatever is under the pointer (the first node up with set_hover).
func _hover(dir: int) -> void:
    var node: Node = null
    var collider: Node = null
    if dir == 0 and not _g.rig.busy and not _g.flow.locked:
        collider = _g.pick(pos).get("collider")
        node = collider
        while node != null and not node.has_method("set_hover"):
            node = node.get_parent()
    if node == _hovered and node == null:
        return
    if _hovered != null and is_instance_valid(_hovered) and _hovered != node:
        _hovered.set_hover(false, null)
    _hovered = node
    if node != null:
        node.set_hover(true, collider)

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
        node.on_press(collider, hit.position)

## Turn one room left (-1) or right (+1); refused while busy. A leaned-in view steps
## back out first.
func turn(dir: int) -> bool:
    if _g.is_busy() or turning:
        return false
    turning = true
    var out: Tween = _g.rig.lean(false)
    if out != null:
        await out.finished
    _g.rig.turn(RoomNav.next(_g.rig.current, dir, RoomNav.sides_of(_g.shift.def)))
    turning = false
    return true

func _exit_tree() -> void:
    Input.set_default_cursor_shape(Input.CURSOR_ARROW)
    Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
