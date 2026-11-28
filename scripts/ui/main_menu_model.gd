class_name MainMenuModel
extends RefCounted
## Pure data + rules for the main menu: the ordered item list and which items show.
## Deliberately free of autoloads so it compiles and unit-tests in the headless
## `-s` runner (where autoloads like SaveSystem/Settings are not registered).

## Ordered menu items: id drives routing, key is the tr() label.
const ITEMS := [
    {"id": "new_game", "key": "UI_MENU_NEW_GAME"},
    {"id": "continue", "key": "UI_MENU_CONTINUE"},
    {"id": "options", "key": "UI_MENU_OPTIONS"},
    {"id": "credits", "key": "UI_MENU_CREDITS"},
    {"id": "debug", "key": "UI_MENU_DEBUG"},
    {"id": "quit", "key": "UI_MENU_QUIT"},
]

## Which item ids to show: Continue only with a save, Debug only when the flag is on.
static func visible_items(has_save: bool, debug_enabled: bool) -> Array:
    var out: Array = []
    for item in ITEMS:
        if item.id == "continue" and not has_save:
            continue
        if item.id == "debug" and not debug_enabled:
            continue
        out.append(item.id)
    return out
