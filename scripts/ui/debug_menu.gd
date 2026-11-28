extends Control
## Debug Menu (milestone #7): jump to any grade that has data, play any cutscene
## (it returns here), or wipe all save slots. Debug runs never write saves.

func _ready() -> void:
    for item in DebugMenuModel.grade_items(ResourceLoader.exists):
        var b := _button(%Grades, item.label, Debug.jump_to_grade.bind(item.n))
        b.disabled = not item.enabled
    for item in DebugMenuModel.cutscene_items():
        _button(%Cutscenes, "%d %s" % [item.n, tr(item.key)], Debug.play_cutscene_number.bind(item.n, Game.DEBUG_MENU))
    %Reset.pressed.connect(func():
        Debug.reset_save()
        %Reset.text = "✓ " + tr("UI_DEBUG_RESET"))
    %Back.pressed.connect(Game.go_menu)
    %Grades.get_child(0).grab_focus()

func _unhandled_input(event: InputEvent) -> void:
    if event.is_action_pressed("ui_cancel"):
        Game.go_menu()

func _button(parent: Node, text: String, cb: Callable) -> Button:
    var b := Button.new()
    b.text = text
    b.pressed.connect(cb)
    parent.add_child(b)
    return b
