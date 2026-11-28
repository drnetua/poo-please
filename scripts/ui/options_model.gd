class_name OptionsModel
extends RefCounted
## Pure helpers for the Audio and Flags options pages (milestone #5) and the
## volume maths Settings applies. Autoload-free so it unit-tests headlessly.

const VOLUME_BUSES := ["Master", "Music", "SFX"]   ## Same order as Settings.BUSES.

static func bus_key(bus: String) -> String:
    return "UI_OPTIONS_" + bus.to_upper()

static func percent(v: float) -> String:
    return "%d%%" % roundi(v * 100.0)

static func muted(v: float) -> bool:
    return v <= 0.0

static func volume_db(v: float) -> float:
    return linear_to_db(maxf(v, 0.0001))

## One {id, key} per flag, in the dictionary's order; keys are UI_FLAG_<ID>.
static func flag_items(flags: Dictionary) -> Array:
    return flags.keys().map(func(id): return {"id": id, "key": "UI_FLAG_" + String(id).to_upper()})
