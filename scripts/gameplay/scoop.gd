extends Node3D
## The nose scoop (room-feel.md), child of the Hand. Shown at N once a scoop is owned;
## it is the pointer there, following it at rate 22 on a plane above the tray.
## A dig is four eased 0.4 s steps — draw back and tip the nose 45°, plunge onto the
## dig point (the load is captured here, at 0.8 s), lift out, carry home to the
## pointer (loose sand spills once it is level). A pour rolls 100° right with a small step left: 0.18 s out, 0.15 s held
## (the load leaves here), 0.30 s back. Greybox mesh sized by the scoop's capacity.

const FOLLOW_RATE := 22.0
const STEP := 0.4
const TIP_DEG := 45.0
const BACK_HEADS := 1.0
const POUR_ROLL_DEG := -100.0
const POUR_STEP := 0.03
const POUR_OUT := 0.18
const POUR_HOLD := 0.15
const POUR_BACK := 0.30
const HEAD_BASE := 0.08    ## Head length of the smallest scoop, metres.
const HOLD_HEIGHT := 0.22  ## Above the tray floor (same plane as the bare hand).

var _g: Node
var _tw: Tween
var _dig := false
var _pouring := false
var _mesh: MeshInstance3D
var _built_for := -1

func setup(gameplay: Node) -> void:
    _g = gameplay
    visible = false

func digging() -> bool:
    return _dig

func capacity() -> int:
    return GradeRules.scoop_capacity(_g.shift)

func head_length() -> float:
    return HEAD_BASE * (1.0 + 0.15 * maxf(capacity() - 2, 0))

## Pieces within this distance of the dig point are scooped.
func radius() -> float:
    return head_length() * 1.2

func _process(delta: float) -> void:
    if _g == null:
        return
    var was_visible := visible
    visible = capacity() > 0 and _g.rig.current == GameEnums.Compass.N and not _g.rig.busy
    if not visible:
        return
    if _built_for != capacity():
        _build()
    if _dig or _pouring:
        return
    var at = _target()
    if at == null:
        return
    # Reappearing (after a turn): start under the pointer instead of gliding in.
    global_position = at if not was_visible else global_position.lerp(at, 1.0 - exp(-FOLLOW_RATE * delta))

func dig(point: Vector3, on_capture: Callable) -> void:
    _kill()
    _dig = true
    var start := global_position
    var hl := head_length()
    _tw = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
    _tw.tween_property(self, "global_position", start + Vector3(0, 0.01, hl * BACK_HEADS), STEP)
    _tw.parallel().tween_property(self, "rotation_degrees:x", -TIP_DEG, STEP)
    _tw.tween_property(self, "global_position", point + Vector3(0, 0.015, 0), STEP)
    _tw.tween_callback(func() -> void: on_capture.call(point))
    _tw.tween_property(self, "global_position", Vector3(point.x, start.y, point.z), STEP)
    _tw.parallel().tween_property(self, "rotation_degrees:x", 0.0, STEP)
    _tw.tween_callback(func() -> void: get_parent().get_parent().get_node("SandMarks").spill(point))
    _tw.tween_method(_steer_home, 0.0, 1.0, STEP)
    _tw.finished.connect(func() -> void: _dig = false)

func abort() -> void:
    _kill()
    rotation_degrees = Vector3.ZERO

## Tip the load out; `on_poured` runs while the scoop is held over.
func pour(on_poured: Callable) -> void:
    _kill()
    _pouring = true
    rotation_degrees.x = 0.0
    var x := position.x
    _tw = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
    _tw.tween_property(self, "rotation_degrees:z", POUR_ROLL_DEG, POUR_OUT)
    _tw.parallel().tween_property(self, "position:x", x - POUR_STEP, POUR_OUT)
    _tw.tween_callback(on_poured)
    _tw.tween_interval(POUR_HOLD)
    _tw.tween_property(self, "rotation_degrees:z", 0.0, POUR_BACK)
    _tw.finished.connect(func() -> void: _pouring = false)

func _kill() -> void:
    if _tw != null and _tw.is_valid():
        _tw.kill()
    _dig = false
    _pouring = false

## Last dig step: glide from where the scoop is toward the current pointer.
func _steer_home(t: float) -> void:
    var at = _target()
    if at != null:
        global_position = global_position.lerp(at, t)

func _target():
    return _g.ray_plane(_g.pointer.pos, get_parent().get_parent().global_position.y + HOLD_HEIGHT)

func _build() -> void:
    _built_for = capacity()
    if _mesh != null:
        _mesh.queue_free()
    var hl := head_length()
    _mesh = MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = Vector3(hl * 0.8, 0.02, hl)
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.85, 0.35, 0.55)
    box.material = mat
    _mesh.mesh = box
    add_child(_mesh)
    var handle := MeshInstance3D.new()
    var hb := BoxMesh.new()
    hb.size = Vector3(0.02, 0.02, 0.16)
    hb.material = mat
    handle.mesh = hb
    handle.position = Vector3(0, 0.03, hl * 0.5 + 0.08)
    _mesh.add_child(handle)
