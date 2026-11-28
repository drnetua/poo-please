extends RefCounted
## SlotSelectModel.rows: empty vs occupied rows, order, stamp format, confirm rule.

func run(t: Callable) -> void:
    var empty := SlotSelectModel.rows([null, null, null])
    t.call(empty.map(func(r): return r.index) == [0, 1, 2], "three rows, indexes 0..2")
    t.call(empty.all(func(r): return not r.occupied and r.stamp == ""), "nulls are empty rows")

    var s := SaveSlot.new()
    s.last_grade = 3
    s.saved_at = 1764320000
    var mixed := SlotSelectModel.rows([null, s, null])
    t.call(mixed[1].occupied and mixed[1].grade == 3, "occupied row carries its grade")
    t.call(mixed[1].stamp.length() == 16 and mixed[1].stamp[10] == " ", "stamp is YYYY-MM-DD HH:MM")
    t.call(not mixed[0].occupied and not mixed[2].occupied, "order kept around an occupied slot")
    t.call(SlotSelectModel.needs_confirm(mixed[1]), "occupied slot needs confirm")
    t.call(not SlotSelectModel.needs_confirm(mixed[0]), "empty slot starts at once")
