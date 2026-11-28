extends Node3D
## A piece of the room that appears once a purchase installs it (glossary: upgrades
## change how the place looks). Visible while GradeRules.value(stat) is at least
## `threshold` (or at most, with `below`); it grows in when it first appears during
## play and is simply there on a resumed shift. Any grade can use it in its blockout.

@export var stat: StringName = &""
@export var threshold: float = 1.0
@export var below := false

var _g: Node
var _shown := false

func setup(gameplay: Node) -> void:
    _g = gameplay
    _shown = _wanted()
    visible = _shown

func _wanted() -> bool:
    var v := GradeRules.value(_g.shift, stat, INF if below else 0.0)
    return v <= threshold if below else v >= threshold

func _process(_delta: float) -> void:
    if _g == null or _shown == _wanted():
        return
    _shown = not _shown
    visible = _shown
    if _shown:
        scale = Vector3.ONE * 0.01
        create_tween().tween_property(self, "scale", Vector3.ONE, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
