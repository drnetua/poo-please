extends Node3D
## The process switch (room N, level-3-plant.md: fast / balanced / precision). Click
## it to cycle the processes the Laboratory has unlocked (RefineryRules.processes);
## the reactor reads `process` when a run starts. Only balanced exists at first.
## Children: "Lever" (with an Area3D), "Lamp" (Label3D).

const ANGLES := {&"fast": -35.0, &"balanced": 0.0, &"precision": 35.0}

var process: StringName = &"balanced"
var _g: Node

func setup(gameplay: Node) -> void:
    _g = gameplay
    add_to_group("process")
    _show()

func on_press(_collider: Node, _point: Vector3) -> void:
    var list := RefineryRules.processes(_g.shift)
    process = list[(list.find(process) + 1) % list.size()]
    Sound.play(&"lever")
    _show()

func set_hover(on: bool, _collider: Node) -> void:
    Highlight.set_on($Lever, on)

func _process(_delta: float) -> void:
    if _g != null:
        visible = RefineryRules.processes(_g.shift).size() > 1   # a switch with one position is not installed

func _show() -> void:
    create_tween().tween_property($Lever, "rotation_degrees:z", ANGLES[process], 0.12)
    $Lamp.text = "UI_PROCESS_" + String(process).to_upper()
