extends Node3D
## The scanner under the stopper (room N). Press and hold the front container for
## scan_time seconds to read its volume, quality and contamination on the visor.
## Scanning is optional; releasing an unscanned container is a guess.

var _g: Node
var _unit: Node3D
var _t := 0.0

func setup(gameplay: Node) -> void:
    _g = gameplay
    add_to_group("scanner")

func hold(unit: Node3D) -> void:
    var belt := get_tree().get_first_node_in_group("belt")
    if belt == null or unit != belt.front() or unit.scanned:
        return
    _unit = unit
    _t = 0.0

func _input(event: InputEvent) -> void:
    if _unit != null and event.is_action_released("interact"):
        _unit = null

func _process(delta: float) -> void:
    if _g == null:
        return
    if _unit != null and is_instance_valid(_unit):
        _t += delta
        $Ring.scale = Vector3.ONE * (1.0 + 0.3 * sin(_t * 20.0))
        if _t >= GradeRules.value(_g.shift, &"scan_time", 1.0):
            _unit.scanned = true
            _unit = null
            Sound.play(&"scan")
    var front: Node3D = get_tree().get_first_node_in_group("belt").front()
    if front != null and front.scanned:
        _g.visor.show_readings(tr("UI_SCAN").format({
            "volume": snappedf(front.state.volume, 0.01),
            "quality": roundi(front.state.quality * 100.0),
            "contamination": roundi(front.state.contamination * 100.0)}))
    else:
        _g.visor.show_readings("")
