extends CanvasLayer
## The visor HUD. Hidden until bought (glossary rule 13). Shows the token balance,
## a readings slot, and a message/dialogue line. All content comes from data.

@onready var _balance: Label = $Root/Balance
@onready var _readings: Label = $Root/Readings
@onready var _message: Label = $Root/Message

func set_hud_visible(on: bool) -> void:
    visible = on

func show_balance(tokens: float) -> void:
    _balance.text = "%s %s" % [tr("UI_TOKENS"), NumberFormat.short(tokens)]

func show_readings(text: String) -> void:
    _readings.text = text

func show_message(text: String) -> void:
    _message.text = text
