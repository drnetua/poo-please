extends Node
## The Assembly Works' automation that works on the rack and frame (level-4-assembly.md
## upgrade branches; the stand, passports and dispatch run their own):
## - "auto_test": the automatic tester tests the next untested rack cell every
##   test_time (a quick test, with the tester's accuracy / PATCH's detection), unless
##   the tester is down;
## - "defect_detection": PATCH sees the defect in every tested cell on the rack;
## - "auto_feed": cells known to be defective leave the rack by themselves;
## - "auto_sort": an empty slot is filled every SORT_TIME with the usable cell nearest
##   the line's charge, blurred by sort_error (matching by hand stays better).
## Nothing runs while the battery is at the stand or the flow is locked.

const SORT_TIME := 0.5

var _g: Node
var _test_t := 0.0
var _sort_t := 0.0
var _rng := RandomNumberGenerator.new()

func setup(gameplay: Node) -> void:
    _g = gameplay
    _rng.randomize()

func _process(delta: float) -> void:
    if _g == null or _g.flow.locked:
        return
    var s: GradeState = _g.shift
    if GradeRules.has(s, &"auto_test"):
        _test_t += delta
        if _test_t >= GradeRules.value(s, &"test_time", 1.0):
            _test_t = 0.0
            _test_one()
    if GradeRules.has(s, &"defect_detection"):
        for c in s.cells:
            if c.tested and c.defect:
                c.checked = true
    if GradeRules.has(s, &"auto_feed"):
        s.cells.assign(s.cells.filter(func(c: Dictionary) -> bool: return not (c.checked and c.defect)))
    if GradeRules.has(s, &"auto_sort") and s.stand == &"":
        _sort_t += delta
        if _sort_t >= SORT_TIME:
            _sort_t = 0.0
            _sort_one()

func _test_one() -> void:
    if get_tree().get_first_node_in_group("fault").is_down(&"tester"):
        return
    for c in _g.shift.cells:
        if not c.tested:
            c.tested = true
            if c.defect and AssemblyRules.quick_reveals(_g.shift, _rng):
                c.checked = true
            Sound.play(&"click_test")
            get_tree().get_first_node_in_group("fault").maybe_break(&"tester")
            return

func _sort_one() -> void:
    var f: Array = _g.shift.frame
    var slot := f.find({})
    if slot < 0:
        return
    var pick := AssemblyRules.match_pick(f, _g.shift.cells, GradeRules.value(_g.shift, &"sort_error", 8.0), _rng)
    if pick >= 0:
        f[slot] = _g.shift.cells.pop_at(pick)
