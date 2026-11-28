extends Node3D
## The shop CRT (room W; part of the room, not an overlay). Lists Shop.available_steps()
## as clickable rows — only the visor until it is bought — under the current plan
## line once plans are issued. Unaffordable rows are dim. Buying shows DELIVERY IN
## PROGRESS, then the purchase lands (hand tools through the delivery hatch, child
## "Hatch"). Child "Screen" is a Node3D on the CRT face; rows are built under it.

const ROW_HEIGHT := 0.052
const ROW_SIZE := Vector3(0.62, 0.048, 0.02)
const DELIVERY_SECONDS := 1.5
const DIM := Color(1, 1, 1, 0.35)
const PLAN_COLOR := Color(1.0, 0.85, 0.4)

var busy := false
var _g: Node
var _shown := ""   ## Signature of what the rows show; rebuild when it changes.

func setup(gameplay: Node) -> void:
    _g = gameplay
    add_to_group("machines")
    $Hatch.taken.connect(_land)

func _process(_delta: float) -> void:
    if _g == null or busy:
        return
    var sig: String = _g.flow.plan_text() + "|" + ",".join(_g.shop.available_steps().map(func(s: UpgradeDef) -> String:
        return "%s:%s" % [s.id, _g.shop.can_buy(s)]))
    if sig != _shown:
        _shown = sig
        _build()

func on_press(collider: Node, _point: Vector3) -> void:
    if collider.has_meta("step"):
        order(collider.get_meta("step"))

## Order a step: false when it can't be bought right now. A rattle in the tube; then
## a hand tool (via_hatch) waits in the delivery hatch until taken, and everything
## else is installed out of sight. The purchase lands at that moment.
func order(step: UpgradeDef) -> bool:
    if busy or _g.is_busy() or not _g.shop.can_buy(step):
        return false
    busy = true
    _clear()
    _row(tr("UI_DELIVERY"), "", 0, null, Color.WHITE)
    Sound.play(&"rattle")
    get_tree().create_timer(DELIVERY_SECONDS).timeout.connect(func() -> void:
        if step.via_hatch:
            _clear()
            _row(tr("UI_DELIVERY_READY"), "", 0, null, Color.WHITE)
            $Hatch.present(step)
        else:
            _land(step))
    return true

func _land(step: UpgradeDef) -> void:
    busy = false
    _shown = "-"   # force a rebuild, even when the catalog is now empty
    _g.shop.buy(step)

func set_hover(on: bool, collider: Node) -> void:
    for label in $Screen.get_children():
        label.outline_size = 0
    if on and collider != null and collider.get_parent() is Label3D and not busy:
        collider.get_parent().outline_size = 6

## The row that offers a step (for the driver/tests), or null.
func row_for(step: UpgradeDef) -> Node3D:
    for label in $Screen.get_children():
        for c in label.get_children():
            if c.get_meta("step", null) == step:
                return label
    return null

func _build() -> void:
    _clear()
    var i := 0
    var plan: String = _g.flow.plan_text()
    if plan != "":
        _row(plan, "", i, null, PLAN_COLOR)
        i += 1
    for s: UpgradeDef in _g.shop.available_steps():
        var color := Color.WHITE if _g.shop.can_buy(s) else DIM
        _row("%s   %s" % [tr(s.title), NumberFormat.short(s.cost)], tr(s.description), i, s, color)
        i += 1

func _clear() -> void:
    for c in $Screen.get_children():
        c.queue_free()

func _row(text: String, sub: String, i: int, step: UpgradeDef, color: Color) -> void:
    var label := Label3D.new()
    label.text = text + ("\n" + sub if sub != "" else "")
    label.font_size = 16
    label.outline_size = 0
    label.pixel_size = 0.0012
    label.modulate = color
    label.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED   # already translated
    label.position = Vector3(0.0, -i * ROW_HEIGHT, 0.0)
    $Screen.add_child(label)
    if step == null:
        return
    var area := Area3D.new()
    area.set_meta("step", step)
    var shape := CollisionShape3D.new()
    shape.shape = BoxShape3D.new()
    shape.shape.size = ROW_SIZE
    area.add_child(shape)
    label.add_child(area)
