extends Node
## Appends timestamped playtest events to user://playtest.log (one JSON object per
## line). Autoload "EventLog". Named log_event() so it does not shadow the builtin log().

const PATH := "user://playtest.log"

func log_event(event: String, data := {}) -> void:
    var line := {
        "t": Time.get_datetime_string_from_system(true),
        "grade": _grade(),
        "event": event,
        "data": data,
    }
    var f := FileAccess.open(PATH, FileAccess.READ_WRITE)
    if f == null:
        f = FileAccess.open(PATH, FileAccess.WRITE)
    if f == null:
        return
    f.seek_end()
    f.store_line(JSON.stringify(line))
    f.close()

func _grade() -> int:
    if Game.shift != null and Game.shift.def != null:
        return Game.shift.def.number
    return 0
