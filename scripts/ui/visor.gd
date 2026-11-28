extends CanvasLayer
## The visor HUD. Hidden until bought (glossary rule 13); put_on() plays the moment
## of putting it on. Shows the live token balance, the box monitor (after the "new
## device", M1.8), readings of the piece in hand, status lines (plan, estimate, QC,
## arm) and a message/dialogue line. Content comes from data and tr() keys.

@onready var _balance: Label = $Root/Balance
@onready var _box_row: Control = $Root/Box
@onready var _box_label: Label = $Root/Box/Label
@onready var _box_bar: ProgressBar = $Root/Box/Bar
@onready var _readings: Label = $Root/Readings
@onready var _status: Label = $Root/Status
@onready var _message: Label = $Root/Message

var balance_text := ""   ## When set, shown in place of the balance (FINAL ACCELERATION's spin).

func _process(_delta: float) -> void:
    if visible and Game.shift != null:
        show_balance(Game.shift.tokens)

## The balance label (the finale pushes in on it).
func balance_label() -> Label:
    return _balance

func set_hud_visible(on: bool) -> void:
    visible = on
    $Root.visible = true

## Putting the visor on (level-1-room.md): it rises to the camera, the screen dims
## for a moment, then the HUD comes on. Await it.
func put_on() -> void:
    visible = true
    $Root.visible = false
    Sound.play(&"visor")
    var frame: Control = $Frame
    frame.visible = true
    frame.modulate.a = 1.0
    frame.position.y = frame.get_viewport_rect().size.y
    var tw := create_tween()
    tw.tween_property(frame, "position:y", 0.0, 0.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
    tw.tween_property($Dim, "color:a", 0.6, 0.15)
    tw.tween_property($Dim, "color:a", 0.0, 0.35)
    tw.tween_property(frame, "modulate:a", 0.0, 0.3)
    await tw.finished
    frame.visible = false
    $Root.visible = true

func show_balance(tokens: float) -> void:
    _balance.text = "%s %s" % [tr("UI_TOKENS"), balance_text if balance_text != "" else NumberFormat.short(tokens)]

func show_box_monitor(on: bool, count: int, capacity: int) -> void:
    _box_row.visible = on
    _box_label.text = tr("UI_BOX_MONITOR").format({"count": count, "capacity": capacity})
    _box_bar.max_value = maxi(capacity, 1)
    _box_bar.value = count

func show_readings(text: String) -> void:
    _readings.text = text

func show_status(text: String) -> void:
    _status.text = text

func show_message(text: String) -> void:
    _message.text = text
