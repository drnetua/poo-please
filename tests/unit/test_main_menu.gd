extends RefCounted
## MainMenuModel.visible_items: Continue needs a save, Debug needs the flag; order kept.

func run(t: Callable) -> void:
    t.call(MainMenuModel.visible_items(true, true) == \
        ["new_game", "continue", "options", "credits", "debug", "quit"],
        "all six when save + debug flag")
    t.call(MainMenuModel.visible_items(false, true) == \
        ["new_game", "options", "credits", "debug", "quit"],
        "no Continue without a save")
    t.call(MainMenuModel.visible_items(true, false) == \
        ["new_game", "continue", "options", "credits", "quit"],
        "no Debug without the flag")
    t.call(MainMenuModel.visible_items(false, false) == \
        ["new_game", "options", "credits", "quit"],
        "neither Continue nor Debug when both off")
