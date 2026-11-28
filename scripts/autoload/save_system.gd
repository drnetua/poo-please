extends Node
## Three save slots at user://slots/slot_N.tres (SaveSlot resources). Autoload "SaveSystem".

const DIR := "user://slots"
const COUNT := 3

func _ready() -> void:
    DirAccess.make_dir_recursive_absolute(DIR)

func path(i: int) -> String:
    return "%s/slot_%d.tres" % [DIR, i]

func has_slot(i: int) -> bool:
    return ResourceLoader.exists(path(i))

func load_slot(i: int) -> SaveSlot:
    if not has_slot(i):
        return null
    return ResourceLoader.load(path(i), "SaveSlot", ResourceLoader.CACHE_MODE_IGNORE) as SaveSlot

func save_slot(slot: SaveSlot) -> int:
    slot.saved_at = int(Time.get_unix_time_from_system())
    return ResourceSaver.save(slot, path(slot.slot_index))

func wipe(i: int) -> void:
    if has_slot(i):
        DirAccess.remove_absolute(path(i))

func slots() -> Array:
    var out := []
    for i in COUNT:
        out.append(load_slot(i))
    return out

func latest_index() -> int:
    var best := -1
    var best_at := -1
    for i in COUNT:
        var s := load_slot(i)
        if s != null and s.saved_at > best_at:
            best_at = s.saved_at
            best = i
    return best
