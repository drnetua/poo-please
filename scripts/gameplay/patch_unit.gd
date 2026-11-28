extends Node3D
## PATCH, the maintenance unit (game-story.md): a tracked chassis, gray-and-yellow
## casing, one blue lens and one amber, a tabby riding on top. He speaks on the visor
## (lines tagged "PATCH:"). His useful work (level-2-hall.md):
## - Repair: a belt jam waits for the player's call (click him) until "patch_auto" is
##   bought, then he goes by himself. He rolls to the jam, works it off, rolls home;
##   the first repair fires "first_repair" (PATCH 2.2).
## - Lingering (2.7): sent to a habitat card, he stands there longer than a check needs.
## Children: "Body" (with an Area3D to click him; the cat rides on it). Grades without
## a belt (the Refinery) get the same PATCH, idling.

const SPEED := 0.5
const JAM_SPOT := Vector3(-0.16, 0.8, -0.3)
const LINGER_SECONDS := 6.0

var _g: Node
var _belt: Node
var _home: Vector3
var _t := 0.0
var _base_y := 0.0
var _going := false   ## On the way to (or at) a job.

func _ready() -> void:
    _base_y = $Body.position.y

func setup(gameplay: Node) -> void:
    _g = gameplay
    _home = position
    add_to_group("patch")
    _belt = get_tree().get_first_node_in_group("belt")
    if _belt != null:
        _belt.jam_changed.connect(_on_jam)

func on_press(_collider: Node, _point: Vector3) -> void:
    if _belt != null and _belt.jammed:
        repair()
    else:
        Sound.play(&"purr")   # the cat answers for him

func set_hover(on: bool, _collider: Node) -> void:
    Highlight.set_on($Body, on)

func repair() -> void:
    if _going or _belt == null or not _belt.jammed:
        return
    _going = true
    await _roll(JAM_SPOT)
    if _belt.jammed:
        _belt.repairing = true
        Sound.play(&"repair")
    else:
        _back()

## Stand by a habitat (the predecessor card): linger, then go back to the belt.
func linger(at_x: float) -> void:
    if _going:
        return
    _going = true
    await _roll(Vector3(clampf(at_x, -1.0, 0.2), position.y, -0.38))
    await get_tree().create_timer(LINGER_SECONDS).timeout
    _back()

func _on_jam(on: bool) -> void:
    if on and GradeRules.has(_g.shift, &"patch_auto"):
        repair()
    elif not on and _belt.repairing:
        _belt.repairing = false
        _g.flow.event("first_repair")
        _back()

func _back() -> void:
    await _roll(_home)
    _going = false

func _roll(to: Vector3) -> void:
    var dist := position.distance_to(to)
    if dist < 0.01:
        return
    Sound.play(&"tracks")
    var tw := create_tween()
    tw.tween_property(self, "position", to, dist / SPEED)
    await tw.finished

func _process(delta: float) -> void:
    _t += delta
    var working: bool = _belt != null and _belt.repairing
    $Body.position.y = _base_y + sin(_t * (9.0 if working else 2.0)) * 0.006
