extends Node3D
## PATCH, the maintenance unit (game-story.md): a tracked chassis, gray-and-yellow
## casing, one blue lens and one amber, a tabby riding on top. Greybox: idles by the
## belt with a small bob. His repair and diagnostics arrive in 9b; he speaks on the
## visor (lines tagged "PATCH:").

var _t := 0.0
var _base_y := 0.0

func _ready() -> void:
    _base_y = $Body.position.y

func _process(delta: float) -> void:
    _t += delta
    $Body.position.y = _base_y + sin(_t * 2.0) * 0.006
