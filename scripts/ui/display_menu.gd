extends Control
## Display options: windowed resolution (sizes >= 1280x720 that fit the screen)
## and a fullscreen toggle. Changes apply immediately and persist via Settings.
## The resolution list is disabled in fullscreen, where the window fills the screen.

@onready var _resolution: OptionButton = %Resolution
@onready var _fullscreen: CheckButton = %Fullscreen

var _sizes: Array = []

func _ready() -> void:
    _sizes = Settings.available_resolutions()
    var current := DisplayModel.pick(Settings.resolution, _sizes)
    for i in _sizes.size():
        _resolution.add_item(DisplayModel.label(_sizes[i]))
        if _sizes[i] == current:
            _resolution.select(i)
    _fullscreen.button_pressed = Settings.fullscreen
    _resolution.disabled = Settings.fullscreen
    _resolution.item_selected.connect(_on_resolution)
    _fullscreen.toggled.connect(_on_fullscreen)
    %Back.pressed.connect(_back)
    _fullscreen.grab_focus()

func _unhandled_input(event: InputEvent) -> void:
    if event.is_action_pressed("ui_cancel"):
        _back()

func _on_resolution(index: int) -> void:
    Settings.set_resolution(_sizes[index])

func _on_fullscreen(on: bool) -> void:
    Settings.set_fullscreen(on)
    _resolution.disabled = on

func _back() -> void:
    Game.go_to(Game.OPTIONS)
