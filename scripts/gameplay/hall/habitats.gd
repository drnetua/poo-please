extends Node3D
## The rows of habitats beyond the belt (level-2-hall.md). Lit windows grow with the
## "habitats" stat — the place looks bigger as the player buys sources. The player's
## own broken room ("BrokenRoom") stays dark among them. A few high-yield habitats
## carry a card (side-lines.md, M2.6): click a lit one to read it on the visor; the
## first time, PATCH goes and stands by it (2.7, optional scene "card").
## Children: "Habitat_<r>_<c>" boxes, "Window_<r>_<c>" panes; card habitats have an
## Area3D child.

const LIT := [[16, 29], [8, 20], [4, 12], [2, 7], [1, 4]]   ## habitats -> lit windows
## Card habitats: name -> [unit number, yield %, its place in the lighting order].
const CARDS := {"Habitat_0_2": ["14-3-0611", 187, 0], "Habitat_1_6": ["14-3-0274", 164, 8],
    "Habitat_2_4": ["14-3-0938", 151, 15]}
const LINGER_DELAY := 3.0

var _g: Node
var _order: Array[String] = []   ## Grid cells in the order they light up.
var _lit_count := -1
var _on := StandardMaterial3D.new()
var _off := StandardMaterial3D.new()

func setup(gameplay: Node) -> void:
    _g = gameplay
    _on.albedo_color = Color(1.0, 0.85, 0.5)
    _on.emission_enabled = true
    _on.emission = Color(1.0, 0.75, 0.4)
    _off.albedo_color = Color(0.08, 0.08, 0.09)
    var cells: Array[String] = []
    for n in get_children():
        if n.name.begins_with("Habitat_") and not CARDS.has(String(n.name)):
            cells.append(String(n.name).trim_prefix("Habitat_"))
    cells.sort_custom(func(a: String, b: String) -> bool: return _rank(a) < _rank(b))
    _order = cells
    for name in CARDS:
        _order.insert(CARDS[name][2], name.trim_prefix("Habitat_"))

func lit() -> int:
    var h := GradeRules.value(_g.shift, &"habitats", 1.0)
    for row in LIT:
        if h >= row[0]:
            return row[1]
    return LIT[-1][1]

func is_lit(habitat: String) -> bool:
    return _order.find(habitat.trim_prefix("Habitat_")) < lit()

func on_press(collider: Node, _point: Vector3) -> void:
    var hab := String(collider.get_parent().name)
    if not CARDS.has(hab) or not is_lit(hab):
        return
    var card: Array = CARDS[hab]
    if not _g.flow.say(tr("MGMT_2_6").format({"unit": card[0], "yield": card[1]})):
        return
    Sound.play(&"scan")
    EventLog.log_event("card", {"unit": card[0]})
    if Game.profile != null:
        Game.profile.mark_scene(&"MGMT_2_6")
    if not _g.shift.seen.has("card"):
        var x: float = collider.get_parent().global_position.x
        get_tree().create_timer(LINGER_DELAY).timeout.connect(func() -> void:
            _g.flow.event("card")
            get_tree().call_group("patch", "linger", x))

func set_hover(on: bool, collider: Node) -> void:
    for name in CARDS:
        Highlight.set_on(get_node_or_null(name), false)
    if on and collider != null and is_lit(String(collider.get_parent().name)):
        Highlight.set_on(collider.get_parent(), true)

func _process(_delta: float) -> void:
    if _g == null or lit() == _lit_count:
        return
    _lit_count = lit()
    for i in _order.size():
        var w := get_node_or_null("Window_" + _order[i]) as MeshInstance3D
        if w != null:
            w.material_override = _on if i < _lit_count else _off

static func _rank(cell: String) -> int:
    var rc := cell.split("_")
    return (int(rc[0]) * 7 + int(rc[1]) * 13) % 31
