extends Control
## Options screen (milestone #5). Display is live; Audio and Flags are still
## placeholders that return here.

const ITEMS := [
    {"id": "display", "key": "UI_OPTIONS_DISPLAY"},
    {"id": "audio", "key": "UI_OPTIONS_AUDIO"},
    {"id": "flags", "key": "UI_OPTIONS_FLAGS"},
    {"id": "back", "key": "UI_MENU_BACK"},
]

func _ready() -> void:
    MenuButtons.build($CenterContainer/Menu, ITEMS, _route)

func _unhandled_input(event: InputEvent) -> void:
    if event.is_action_pressed("ui_cancel"):
        Game.go_menu()

func _route(id: String) -> void:
    match id:
        "display":
            Game.go_to(Game.DISPLAY)
        "audio":
            Game.go_placeholder("UI_OPTIONS_AUDIO", Game.OPTIONS)
        "flags":
            Game.go_placeholder("UI_OPTIONS_FLAGS", Game.OPTIONS)
        "back":
            Game.go_menu()
