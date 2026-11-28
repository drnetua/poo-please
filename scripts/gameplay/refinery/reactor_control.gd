extends Node3D
## A one-click reactor control (room N): the trigger starts a run, the coolant lever
## vents heat. `action` picks which; a refused trigger wobbles. Child "Handle" moves.

@export_enum("trigger", "coolant") var action: String = "trigger"

func on_press(_collider: Node, _point: Vector3) -> void:
    var reactor := get_tree().get_first_node_in_group("reactor")
    if action == "coolant":
        reactor.vent()
        Sound.play(&"whoosh")
        _move(-40.0)
    elif reactor.start():
        _move(-25.0)
    else:
        _move(6.0)

func set_hover(on: bool, _collider: Node) -> void:
    Highlight.set_on($Handle, on)

func _move(angle: float) -> void:
    var tw := create_tween()
    tw.tween_property($Handle, "rotation_degrees:x", angle, 0.08)
    tw.tween_property($Handle, "rotation_degrees:x", 0.0, 0.2)
