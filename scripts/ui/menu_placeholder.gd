extends Control
## Shared "coming soon" screen for menu routes whose real screens are later
## milestones (#5 Options, #6 Credits, #7 Debug). The title tr() key is handed in
## via Game.pending_placeholder_title. Back (button or ui_cancel) returns to the menu.

func _ready() -> void:
    var menu: VBoxContainer = $CenterContainer/Menu
    menu.get_node("Title").text = tr(Game.pending_placeholder_title)
    menu.get_node("Body").text = tr("UI_COMING_SOON")
    var back: Button = menu.get_node("Back")
    back.text = tr("UI_MENU_BACK")
    back.pressed.connect(_back)
    back.grab_focus()

func _unhandled_input(event: InputEvent) -> void:
    if event.is_action_pressed("ui_cancel"):
        _back()

func _back() -> void:
    Game.go_to(Game.placeholder_back)
