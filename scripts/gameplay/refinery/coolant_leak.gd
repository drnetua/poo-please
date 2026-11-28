extends Node3D
## The coolant loop's leak (level-3-plant.md: PATCH "fixes leaks and overheating").
## A run may spring a leak (leak_chance per run). While it leaks the loop does not
## cool, so heat only goes down by venting by hand. It is worked off by PATCH
## (repair_time; group "fault", the same contract as the Hall's belt jam) or by the
## player clicking the pipe (manual_clear per click). Child "Spray" shows the leak.

signal jam_changed(on: bool)

var jammed := false
var repairing := false
@export var repair_spot := Vector3(0.38, 0.8, -0.3)
var _left := 0.0
var _g: Node
var _rng := RandomNumberGenerator.new()

func setup(gameplay: Node) -> void:
    _g = gameplay
    add_to_group("fault")
    add_to_group("leak")
    _rng.randomize()
    $Spray.visible = false

## Roll for a leak when a run starts.
func maybe_leak() -> void:
    if not jammed and _rng.randf() < GradeRules.value(_g.shift, &"leak_chance", 0.1):
        jammed = true
        _left = 1.0
        $Spray.visible = true
        Sound.play(&"jam")
        jam_changed.emit(true)

func on_press(_collider: Node, _point: Vector3) -> void:
    if jammed:
        Sound.play(&"rattle")
        _work(GradeRules.value(_g.shift, &"manual_clear", 0.1))

func set_hover(on: bool, _collider: Node) -> void:
    Highlight.set_on(self, on and jammed)

func _process(delta: float) -> void:
    if _g != null and jammed and repairing:
        _work(delta / GradeRules.value(_g.shift, &"repair_time", 8.0))
    if jammed:
        $Spray.rotation_degrees.y += delta * 400.0

func _work(amount: float) -> void:
    _left -= amount
    if _left > 0.001:
        return
    jammed = false
    $Spray.visible = false
    jam_changed.emit(false)
