extends Control
## Flags options: one toggle per Settings flag (debug tools, skip cutscenes,
## reduced motion). Changes persist via Settings at once.

func _ready() -> void:
    var first: CheckButton = null
    for item in OptionsModel.flag_items(Settings.flags):
        var toggle := CheckButton.new()
        toggle.text = tr(item.key)
        toggle.button_pressed = Settings.flags[item.id]
        var id: String = item.id
        toggle.toggled.connect(func(on: bool): Settings.set_flag(id, on))
        %Rows.add_child(toggle)
        if first == null:
            first = toggle
    %Back.pressed.connect(_back)
    first.grab_focus()

func _unhandled_input(event: InputEvent) -> void:
    if event.is_action_pressed("ui_cancel"):
        _back()

func _back() -> void:
    Game.go_to(Game.OPTIONS)
