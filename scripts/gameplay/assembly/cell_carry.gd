extends Node3D
## The Assembly Director's hand: one Energy Cell at a time (GradeState.held), shown
## low and to the right in front of the camera. Click a cell to lift it, click the
## tester, a frame slot, the rack or the discard chute to set it down. In group
## "machines": turning is refused while a cell is held (it would have nowhere to go).

const HOLD := Vector3(0.1, -0.09, -0.3)   ## Camera space, metres.

var busy: bool:
    get:
        return _g != null and not _g.shift.held.is_empty()

var _g: Node
var _shown := {}

func setup(gameplay: Node) -> void:
    _g = gameplay
    add_to_group("carry")
    add_to_group("machines")

func holding() -> bool:
    return busy

## Lift a cell (the hand must be empty).
func take(cell: Dictionary) -> void:
    _g.shift.held = cell
    Sound.play(&"click_test")

## Hand the held cell over and empty the hand ({} if nothing was held).
func give() -> Dictionary:
    var c: Dictionary = _g.shift.held
    _g.shift.held = {}
    return c

func _process(_delta: float) -> void:
    if _g == null:
        return
    var cam: Camera3D = _g.camera()
    global_transform = cam.global_transform * Transform3D(Basis(), HOLD)
    if _shown != _g.shift.held:
        _shown = _g.shift.held.duplicate()
        for c in get_children():
            c.queue_free()
        if not _shown.is_empty():
            add_child(CellLook.make(_shown, "Cell"))
