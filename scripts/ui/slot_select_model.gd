class_name SlotSelectModel
extends RefCounted
## Pure row data for the Slot Select screen (milestone #3). Autoload-free so the
## headless runner can test it; the scene script turns rows into tr()'d labels.

## `slots` is SaveSystem.slots(): one SaveSlot or null per index.
## Each row: {index, occupied, grade, stamp}; stamp is "YYYY-MM-DD HH:MM" or "".
static func rows(slots: Array) -> Array:
    var out := []
    for i in slots.size():
        var s: SaveSlot = slots[i]
        out.append({
            "index": i,
            "occupied": s != null,
            "grade": s.last_grade if s != null else 0,
            "stamp": stamp(s.saved_at) if s != null else "",
        })
    return out

## Local time: the Time helper formats UTC, so add the system's offset (minutes).
static func stamp(unix: int) -> String:
    var local := unix + int(Time.get_time_zone_from_system().bias) * 60
    return Time.get_datetime_string_from_unix_time(local, true).left(16)

static func needs_confirm(row: Dictionary) -> bool:
    return row.occupied
