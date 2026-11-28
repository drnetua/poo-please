extends Control
## Credits (milestone #6): placeholder credits plus the Godot licence notice.
## Back or Esc returns to the main menu.

func _ready() -> void:
    # The engine ships its own licence text, so the notice always matches this build.
    $CenterContainer/Menu/Scroll/Body/Godot.text = tr("UI_CREDITS_GODOT") + "\n\n" + Engine.get_license_text()
    %Back.pressed.connect(Game.go_menu)
    %Back.grab_focus()

func _unhandled_input(event: InputEvent) -> void:
    if event.is_action_pressed("ui_cancel"):
        Game.go_menu()
