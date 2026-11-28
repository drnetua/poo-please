extends CanvasLayer
## The visor HUD. Hidden until bought (glossary rule 13). Shows the live token balance,
## the box monitor (after the "new device", M1.8), readings of the piece in hand,
## status lines (plan, estimate, QC, arm) and a message/dialogue line. Content
## comes from data and tr() keys.

@onready var _balance: Label = $Root/Balance
@onready var _box_row: Control = $Root/Box
@onready var _box_label: Label = $Root/Box/Label
@onready var _box_bar: ProgressBar = $Root/Box/Bar
@onready var _readings: Label = $Root/Readings
@onready var _status: Label = $Root/Status
@onready var _message: Label = $Root/Message

func _process(_delta: float) -> void:
    if visible and Game.shift != null:
        show_balance(Game.shift.tokens)

func set_hud_visible(on: bool) -> void:
    visible = on

func show_balance(tokens: float) -> void:
    _balance.text = "%s %s" % [tr("UI_TOKENS"), NumberFormat.short(tokens)]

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
