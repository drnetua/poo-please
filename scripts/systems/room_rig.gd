extends Node3D
## Fixed-workstation camera. Three stations (N/W/E); you turn between them.
## Numbers are from design/room-feel.md and tunable here (feel, not balance).

const FOV := 50.0
const TURN_TIME := 0.55        ## seconds to swing between stations
const FREE_LOOK_YAW := 5.0     ## degrees of drift toward the mouse
const FREE_LOOK_PITCH := 2.0
const FREE_LOOK_SPEED := 8.0
const SHAKE_MAX_DEG := 0.9
const LEAN_DISTANCE := 0.3     ## Store lean-in: about halfway to filling the frame...
const LEAN_TIME := 0.45        ## ...in this many seconds.

@onready var _camera: Camera3D = $Camera

var current: int = GameEnums.Compass.N
var busy := false
var leaned := false
var _lean := 0.0               ## Current lean along the station's forward axis, metres.
var _lean_tw: Tween
var _stations := {}            ## compass side -> Transform3D
var _base_basis: Basis
var _shake := 0.0

func _ready() -> void:
    _camera.fov = FOV
    for child in get_children():
        if child is Marker3D and String(child.name).begins_with("Station_"):
            var side := _side_from_name(String(child.name))
            if side >= 0:
                _stations[side] = child.transform
    if _stations.has(current):
        _camera.transform = _stations[current]
    _base_basis = _camera.transform.basis

## Swing to a station (GameEnums.Compass), eased, refused while busy (room-feel.md).
func turn(to_side: int) -> void:
    if busy or not _stations.has(to_side):
        return
    busy = true
    current = to_side
    _stop_lean()
    Sound.play(&"whoosh")
    var tw := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
    tw.tween_property(_camera, "transform", _stations[to_side], TURN_TIME)
    tw.finished.connect(func() -> void:
        _base_basis = _camera.transform.basis
        busy = false)

## Glide toward (or back from) what the station looks at. Returns the tween to await,
## or null when there is nothing to do.
func lean(on: bool) -> Tween:
    if busy or leaned == on:
        return null
    leaned = on
    if _lean_tw != null and _lean_tw.is_valid():
        _lean_tw.kill()
    _lean_tw = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
    _lean_tw.tween_property(self, "_lean", LEAN_DISTANCE if on else 0.0, LEAN_TIME)
    return _lean_tw

func _stop_lean() -> void:
    if _lean_tw != null and _lean_tw.is_valid():
        _lean_tw.kill()
    leaned = false
    _lean = 0.0

func shake(strength: float) -> void:
    _shake = clampf(strength, 0.0, 1.0)

func _process(delta: float) -> void:
    if busy:
        return
    _shake = maxf(0.0, _shake - delta * 2.0)
    var size := Vector2(get_viewport().get_visible_rect().size)
    if size.x <= 0.0 or size.y <= 0.0:
        return
    var off := (get_viewport().get_mouse_position() / size - Vector2(0.5, 0.5)) * 2.0
    var drift := Basis.from_euler(Vector3(
        deg_to_rad(-off.y * FREE_LOOK_PITCH),
        deg_to_rad(-off.x * FREE_LOOK_YAW),
        0.0))
    var roll := Basis(Vector3.FORWARD, deg_to_rad(randf_range(-1.0, 1.0) * SHAKE_MAX_DEG * _shake))
    var target := _base_basis * drift * roll
    _camera.basis = _camera.basis.slerp(target, clampf(delta * FREE_LOOK_SPEED, 0.0, 1.0))
    if _stations.has(current):
        var st: Transform3D = _stations[current]
        _camera.position = st.origin - st.basis.z * _lean

func _side_from_name(n: String) -> int:
    match n.trim_prefix("Station_"):
        "N": return GameEnums.Compass.N
        "E": return GameEnums.Compass.E
        "S": return GameEnums.Compass.S
        "W": return GameEnums.Compass.W
        _: return -1
