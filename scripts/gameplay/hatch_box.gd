extends Node3D
## The collection box as seen at E (child of the Collector). Turning to E with pieces
## in the box makes it rise into frame from below, "as if in invisible hands"; click
## it to slide it into the hatch, then the lever works. The machine gives it back
## empty and it sinks home. Turning away un-inserted sends it home too. While it is
## away, N's box is gone (collection_box.gd checks `trip.away()`).

const RISE := 0.45      ## Metres it rises from below the frame.
const INTO := 0.22      ## Metres it slides into the hatch.
const TIME := 0.45

var trip := BoxTrip.new()
var _g: Node
var _home: Vector3

func setup(gameplay: Node) -> void:
    _g = gameplay
    add_to_group("hatch_box")
    _home = position
    visible = false

func _process(_delta: float) -> void:
    if _g == null or _g.rig.busy:
        return
    var at_e: bool = _g.rig.current == GameEnums.Compass.E
    if at_e and trip.can_raise(not _g.shift.box.is_empty()):
        raise()
    elif not at_e and trip.state == BoxTrip.State.RAISED:
        trip.send_home()
        trip.arrive()
        visible = false

func raise() -> void:
    if not trip.raise():
        return
    visible = true
    position = _home - Vector3(0, RISE, 0)
    create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT) \
        .tween_property(self, "position", _home, TIME)

func on_press(_collider: Node, _point: Vector3) -> void:
    insert()

## Slide into the hatch; `instant` for auto-unload (no one is watching).
func insert(instant: bool = false) -> bool:
    if instant and trip.state == BoxTrip.State.HOME:
        trip.raise()
    if not trip.insert():
        return false
    Sound.play(&"hatch")
    if instant:
        visible = false
        return true
    create_tween().tween_property(self, "position", _home + Vector3(INTO, 0, 0), TIME)
    get_tree().create_timer(TIME).timeout.connect(func() -> void: visible = false)
    return true

## The machine gives the empty box back; it sinks home.
func give_back() -> void:
    if not trip.send_home():
        return
    if _g.rig.current != GameEnums.Compass.E:
        trip.arrive()
        return
    visible = true
    position = _home + Vector3(INTO, 0, 0)
    var tw := create_tween().set_trans(Tween.TRANS_SINE)
    tw.tween_property(self, "position", _home, TIME)
    tw.tween_property(self, "position", _home - Vector3(0, RISE, 0), TIME)
    tw.tween_callback(func() -> void:
        visible = false
        trip.arrive())

func set_hover(on: bool, _collider: Node) -> void:
    Highlight.set_on(self, on and trip.state == BoxTrip.State.RAISED)
