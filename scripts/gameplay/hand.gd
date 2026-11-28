extends Node3D
## The bare hand (room N): press and hold a piece to lift it, shake the mouse to
## knock litter off (Cleaning), release over the box to put it in. Released anywhere
## else, or shaken until it breaks, the piece falls back into the tray.
## Child of the Tray; the box is found in group "collection_box".

const HOLD_HEIGHT := 0.22   ## Above the tray floor, metres.
const SHAKE_SMOOTH := 10.0  ## Per second; evens out per-frame mouse spikes (~0.1 s).

var _g: Node
var _held: RigidBody3D
var _motion := 0.0   ## Mouse travel this frame, pixels.
var _strain := 0.0
var _speed := 0.0    ## Smoothed shake speed, screen heights per second.

func setup(gameplay: Node) -> void:
    _g = gameplay

func holding() -> RigidBody3D:
    return _held

func grab(piece: RigidBody3D) -> void:
    if _held != null or _g.is_busy():
        return
    _held = piece
    _strain = 0.0
    _speed = 0.0
    piece.freeze = true

func _input(event: InputEvent) -> void:
    if _held == null:
        return
    if event is InputEventMouseMotion:
        _motion += event.relative.length()
    elif event.is_action_released("interact"):
        release(event.position)

func _process(delta: float) -> void:
    if _g == null:
        return
    if _held == null:
        _g.visor.show_readings("")
        return
    _follow(get_viewport().get_mouse_position())
    var raw := _motion / get_viewport().get_visible_rect().size.y / maxf(delta, 0.001)
    _motion = 0.0
    _speed = lerpf(_speed, raw, clampf(delta * SHAKE_SMOOTH, 0.0, 1.0))
    _strain = Cleaning.step(_held.state, _speed, delta, GradeRules.clean_rate(_g.shift), _strain)
    if _strain < 0.0:
        _drop_back()   # shaken too hard: it broke and falls back dirty
        return
    if _g.shift.visor_on:
        _g.visor.show_readings(tr("UI_READINGS").format({
            "quality": roundi(_held.state.quality * 100.0),
            "clean": roundi((1.0 - _held.state.contamination) * 100.0)}))

## Let go at a screen point: into the box if over it, else back into the tray.
func release(screen_pos: Vector2) -> void:
    if _held == null:
        return
    var hit: Dictionary = _g.pick(screen_pos, [_held.get_rid()])
    var box: Node = get_tree().get_first_node_in_group("collection_box")
    var piece := _held
    _held = null
    if box != null and hit.get("collider") != null and box.is_ancestor_of(hit.collider):
        box.accept(piece)
    else:
        get_parent().drop(piece)

func _drop_back() -> void:
    var piece := _held
    _held = null
    get_parent().drop(piece)

## Keep the held piece under the cursor on a plane above the tray.
func _follow(screen_pos: Vector2) -> void:
    var cam: Camera3D = _g.camera()
    var plane := Plane(Vector3.UP, get_parent().global_position.y + HOLD_HEIGHT)
    var at = plane.intersects_ray(cam.project_ray_origin(screen_pos), cam.project_ray_normal(screen_pos))
    if at != null:
        _held.global_position = at
