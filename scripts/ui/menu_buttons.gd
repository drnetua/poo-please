class_name MenuButtons
extends RefCounted
## Builds a vertical list of tr()-labelled buttons from {id, key} items, calls
## `on_pressed(id)` when one is pressed, and focuses the first for keyboard/gamepad.

static func build(parent: Control, items: Array, on_pressed: Callable) -> void:
    var first: Button = null
    for item in items:
        var button := Button.new()
        button.text = parent.tr(item.key)
        button.pressed.connect(on_pressed.bind(item.id))
        parent.add_child(button)
        if first == null:
            first = button
    if first != null:
        first.grab_focus()
