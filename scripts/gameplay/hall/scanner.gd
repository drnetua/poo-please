extends Node3D
## The scanner under the stopper (room N). Press and hold the front container for
## scan_time seconds to read its volume, quality and contamination exactly. Scanning
## is optional; releasing an unscanned container is a guess. With "auto_scan" it scans
## the front container by itself, less accurately (scan_noise); a manual scan of it
## still reads exactly (the manual-action bonus) and with "rescan" PATCH rescans the
## doubtful ones exactly. Child "Ring" pulses while scanning.

var _g: Node
var _unit: Node3D   ## Held by the player.
var _t := 0.0
var _auto_t := 0.0
var _rng := RandomNumberGenerator.new()

func setup(gameplay: Node) -> void:
    _g = gameplay
    add_to_group("scanner")
    _rng.randomize()

func hold(unit: Node3D) -> void:
    var belt := get_tree().get_first_node_in_group("belt")
    if belt == null or unit != belt.front() or unit.exact:
        return
    _unit = unit
    _t = 0.0

func _input(event: InputEvent) -> void:
    if _unit != null and event.is_action_released("interact"):
        _unit = null

func _process(delta: float) -> void:
    if _g == null:
        return
    var scan_time := GradeRules.value(_g.shift, &"scan_time", 1.0)
    var front: Node3D = get_tree().get_first_node_in_group("belt").front()
    if _unit != null and is_instance_valid(_unit) and _unit == front:
        _t += delta
        $Ring.scale = Vector3.ONE * (1.0 + 0.3 * sin(_t * 20.0))
        if _t >= scan_time:
            _unit.read(Vector2(_unit.state.quality, _unit.state.contamination), true)
            _unit = null
            Sound.play(&"scan")
    elif front != null and not front.scanned and GradeRules.has(_g.shift, &"auto_scan"):
        _auto_t += delta
        if _auto_t >= scan_time:
            _auto_t = 0.0
            _auto_scan(front)
    _show(front)

func _auto_scan(unit: Node3D) -> void:
    var r := HallRules.auto_read(unit.state, _g.shift, _rng)
    var exact := GradeRules.has(_g.shift, &"rescan") and HallRules.doubtful(r, _g.shift)
    unit.read(Vector2(unit.state.quality, unit.state.contamination) if exact else r, exact)
    Sound.play(&"scan")

func _show(front: Node3D) -> void:
    if _g.flow.locked:
        return
    if front == null or not front.scanned:
        _g.visor.show_readings("")
        return
    var text := tr("UI_SCAN").format({"volume": snappedf(front.state.volume, 0.01),
        "quality": roundi(front.reading.x * 100.0), "contamination": roundi(front.reading.y * 100.0)})
    _g.visor.show_readings(text if front.exact else tr("UI_SCAN_AUTO").format({"scan": text}))
