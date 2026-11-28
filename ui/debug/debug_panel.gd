extends CanvasLayer
## Debug overlay. Builds its controls in code and calls the Debug autoload.
## Toggled by the Debug autoload (debug_toggle action).

const GRADES := 5
const CUTSCENES := 7
const TIME_SCALES := [1.0, 10.0, 100.0]

func _ready() -> void:
    var vbox: VBoxContainer = $Panel/VBox
    _row(vbox, "Grade", GRADES, func(n: int) -> void:
        Debug.jump_to_grade(n)
        visible = false)
    _row(vbox, "Cutscene", CUTSCENES, func(n: int) -> void:
        Debug.play_cutscene_number(n)
        visible = false)
    _time_row(vbox)
    _button(vbox, "+1000 tokens", func() -> void: Debug.give_tokens(1000.0))
    _button(vbox, "Reset save", func() -> void: Debug.reset_save())

func _row(parent: Node, label: String, count: int, cb: Callable) -> void:
    var h := HBoxContainer.new()
    var l := Label.new()
    l.text = label
    h.add_child(l)
    for i in range(1, count + 1):
        var b := Button.new()
        b.text = str(i)
        b.pressed.connect(cb.bind(i))
        h.add_child(b)
    parent.add_child(h)

func _time_row(parent: Node) -> void:
    var h := HBoxContainer.new()
    var l := Label.new()
    l.text = "Time"
    h.add_child(l)
    for s: float in TIME_SCALES:
        var b := Button.new()
        b.text = "x%d" % int(s)
        b.pressed.connect(func() -> void: Debug.set_time_scale(s))
        h.add_child(b)
    parent.add_child(h)

func _button(parent: Node, text: String, cb: Callable) -> void:
    var b := Button.new()
    b.text = text
    b.pressed.connect(cb)
    parent.add_child(b)
