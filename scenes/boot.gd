extends Node
## First scene run at launch. Initialises, then hands off to the main menu.

func _ready() -> void:
    # Deferred: changing scenes synchronously from the first scene's _ready() hits
    # "Parent node is busy adding/removing children" while the tree is still building.
    Game.go_menu.call_deferred()
