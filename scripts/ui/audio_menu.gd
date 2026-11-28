extends Control
## Audio options: one 0–100% slider per bus (Master, Music, SFX). Changes apply
## at once and persist via Settings; 0 mutes the bus.

func _ready() -> void:
    var first: HSlider = null
    for bus in OptionsModel.VOLUME_BUSES:
        var slider := _add_row(bus)
        if first == null:
            first = slider
    %Back.pressed.connect(_back)
    first.grab_focus()

func _unhandled_input(event: InputEvent) -> void:
    if event.is_action_pressed("ui_cancel"):
        _back()

func _add_row(bus: String) -> HSlider:
    var row := HBoxContainer.new()
    row.add_theme_constant_override("separation", 12)
    var name_label := Label.new()
    name_label.text = tr(OptionsModel.bus_key(bus))
    name_label.custom_minimum_size.x = 200
    var slider := HSlider.new()
    slider.max_value = 1.0
    slider.step = 0.05
    slider.custom_minimum_size.x = 300
    slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
    slider.value = Settings.get_volume(bus)
    var readout := Label.new()
    readout.custom_minimum_size.x = 60
    readout.text = OptionsModel.percent(slider.value)
    slider.value_changed.connect(func(v: float):
        readout.text = OptionsModel.percent(v)
        Settings.set_volume(bus, v))
    for child in [name_label, slider, readout]:
        row.add_child(child)
    %Rows.add_child(row)
    return slider

func _back() -> void:
    Game.go_to(Game.OPTIONS)
