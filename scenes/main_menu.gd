extends Control
## Top-level menu (milestone #2). Builds its buttons in code from MainMenuModel.ITEMS
## and routes by id. New Game opens Slot Select; Continue resumes the latest slot;
## Options opens its screen; Credits / Debug route to the shared placeholder
## (their own screens are milestones #6/#7).
## The item list and visibility rules live in MainMenuModel (autoload-free, testable).

func _ready() -> void:
    var shown := MainMenuModel.visible_items(SaveSystem.latest_index() >= 0, Settings.flags.get("debug_enabled", false))
    var items := MainMenuModel.ITEMS.filter(func(item): return shown.has(item.id))
    MenuButtons.build($CenterContainer/Menu, items, _route)

func _route(id: String) -> void:
    match id:
        "new_game":
            Game.go_to(Game.SLOT_SELECT)
        "continue":
            Game.continue_slot(SaveSystem.latest_index())
        "options":
            Game.go_to(Game.OPTIONS)
        "credits":
            Game.go_placeholder("UI_MENU_CREDITS")
        "debug":
            Game.go_placeholder("UI_MENU_DEBUG")
        "quit":
            get_tree().quit()
