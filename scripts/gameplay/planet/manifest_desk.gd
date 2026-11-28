extends Node3D
## Transport control in E (level-5-sheet.md): MANIFEST and the SEND lever. Click the
## manifest to sign it: the next load on the current route shows on the visor (LOAD,
## ROUTE, ETA, VALUE) and the lever is armed. Pull SEND: the load leaves the Works
## along the route (PlanetRules.send) with whatever can go at that moment. Refused,
## with a wobble and a line, when there is no route or nothing can go.
## Children: "Manifest" (with an Area3D and an "Ink" mark shown while signed), "Lever".

const LEVER_ANGLE := 50.0

var busy := false   # never blocks a turn
var signed := false
var _g: Node

func setup(gameplay: Node) -> void:
    _g = gameplay
    add_to_group("manifest_desk")
    $Manifest/Ink.visible = false

func on_press(collider: Node, _point: Vector3) -> void:
    if collider.get_parent().name == "Lever":
        send()
    else:
        sign_manifest()

## Sign the manifest for the next load (false, with the reason on the visor, when refused).
func sign_manifest() -> bool:
    var why := _refusal()
    if why != "":
        _g.visor.show_message(tr(why))
        _wobble($Manifest)
        return false
    var board := get_tree().get_first_node_in_group("dispatch_board")
    var m := PlanetRules.manifest(board.route, _g.shift)
    m.route = board.route_names(board.route)
    _g.visor.show_message(tr("UI_MANIFEST").format(m))
    Sound.play(&"rustle")
    signed = true
    $Manifest/Ink.visible = true
    return true

## Pull SEND: false when refused (not signed, no route, nothing can go).
func send() -> bool:
    if _g.flow.locked or not signed or _refusal() != "":
        _lever(8.0)
        if not signed and not _g.flow.locked:
            _g.visor.show_message(tr("UI_SIGN_FIRST"))
        return false
    var board := get_tree().get_first_node_in_group("dispatch_board")
    var sh := PlanetRules.send(board.route, _g.shift)
    signed = false
    $Manifest/Ink.visible = false
    Sound.play(&"lever")
    Sound.play(&"send_horn")
    if _g.rig.current == GameEnums.Compass.E:
        _g.rig.shake(0.6)
    _lever(LEVER_ANGLE)
    EventLog.log_event("send", {"count": sh.count, "pay": sh.pay})
    get_tree().get_first_node_in_group("fault").maybe_break(sh.via)
    return true

## Why nothing can be signed or sent now ("" when it can).
func _refusal() -> String:
    var board := get_tree().get_first_node_in_group("dispatch_board")
    if board.route.is_empty():
        return "UI_NO_ROUTE"
    if _g.shift.waiting <= 0:
        return "UI_NOTHING_WAITING"
    if PlanetRules.load_size(_g.shift) <= 0:
        return "UI_FLEET_OUT"
    return ""

func set_hover(on: bool, collider: Node) -> void:
    for n in [$Lever, $Manifest]:
        Highlight.set_on(n, false)
    if on and collider != null:
        Highlight.set_on(collider.get_parent(), true)

func _lever(angle: float) -> void:
    var tw := create_tween()
    tw.tween_property($Lever, "rotation_degrees:z", angle, 0.15)
    tw.tween_property($Lever, "rotation_degrees:z", 0.0, 0.4)

func _wobble(n: Node3D) -> void:
    var tw := create_tween()
    tw.tween_property(n, "rotation_degrees:y", 4.0, 0.05)
    tw.tween_property(n, "rotation_degrees:y", 0.0, 0.08)
