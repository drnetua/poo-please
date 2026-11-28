extends Node3D
## The discard chute (room N): click it with a cell in hand and the cell is gone for
## good: the way out for a defective cell (level-4-assembly.md, cycle step 8).

var _g: Node

func setup(gameplay: Node) -> void:
    _g = gameplay

func on_press(_collider: Node, _point: Vector3) -> void:
    var carry := get_tree().get_first_node_in_group("carry")
    if not carry.holding():
        var tw := create_tween()
        tw.tween_property(self, "rotation_degrees:y", 4.0, 0.05)
        tw.tween_property(self, "rotation_degrees:y", 0.0, 0.08)
        return
    var cell: Dictionary = carry.give()
    Sound.play(&"plop")
    EventLog.log_event("discard", {"defect": cell.defect, "checked": cell.checked})
    _g.flow.say(tr("UI_CELL_DISCARDED"))

func set_hover(on: bool, _collider: Node) -> void:
    Highlight.set_on(self, on)
