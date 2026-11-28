extends Control
## Slot Select (milestone #3): New Game picks one of three slots. Empty slots start
## at once; occupied ones ask to overwrite first. Row data comes from SlotSelectModel.

@onready var _confirm: ConfirmationDialog = %Confirm
var _rows: Array
var _pending := -1

func _ready() -> void:
    _confirm.ok_button_text = tr("UI_YES")
    _confirm.cancel_button_text = tr("UI_NO")
    _confirm.title = tr("UI_CONFIRM")
    _confirm.confirmed.connect(func(): Game.new_game(_pending))
    # Safe default: focus No on open; after No/Esc, return focus to the picked row.
    _confirm.about_to_popup.connect(func(): _confirm.get_cancel_button().grab_focus.call_deferred())
    _confirm.canceled.connect(func(): _menu().get_child(_pending + 1).grab_focus())
    _rows = SlotSelectModel.rows(SaveSystem.slots())
    var items := _rows.map(func(row): return {"id": str(row.index), "key": _label(row)})
    items.append({"id": "back", "key": "UI_MENU_BACK"})
    MenuButtons.build(_menu(), items, _route)

func _menu() -> VBoxContainer:
    return $CenterContainer/Menu   ## child 0 is the Title, so row i is child i + 1

func _unhandled_input(event: InputEvent) -> void:
    if event.is_action_pressed("ui_cancel") and not _confirm.visible:
        Game.go_menu()

func _label(row: Dictionary) -> String:
    var state := tr("UI_SLOT_EMPTY")
    if row.occupied:
        state = "%s · %s" % [tr("UI_SLOT_GRADE") % row.grade, row.stamp]
    return "%s — %s" % [tr("UI_SLOT") % (row.index + 1), state]

func _route(id: String) -> void:
    if id == "back":
        Game.go_menu()
        return
    var row: Dictionary = _rows[int(id)]
    if SlotSelectModel.needs_confirm(row):
        _pending = row.index
        _confirm.popup_centered()
    else:
        Game.new_game(row.index)
