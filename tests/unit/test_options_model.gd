extends RefCounted
## OptionsModel: bus label keys, percent readout, volume/mute maths, flag items.

func run(t: Callable) -> void:
    t.call(OptionsModel.VOLUME_BUSES.map(OptionsModel.bus_key) == \
        ["UI_OPTIONS_MASTER", "UI_OPTIONS_MUSIC", "UI_OPTIONS_SFX"], "bus label keys")
    var csv := FileAccess.get_file_as_string("res://text/dialogue.csv")
    t.call(OptionsModel.VOLUME_BUSES.all(func(b): return csv.contains("\n" + OptionsModel.bus_key(b) + ",")),
        "every bus key has a translation row")

    t.call(OptionsModel.percent(0.0) == "0%" and OptionsModel.percent(0.55) == "55%" \
        and OptionsModel.percent(1.0) == "100%", "percent readout")

    t.call(OptionsModel.muted(0.0) and not OptionsModel.muted(0.05), "0 mutes, anything above doesn't")
    t.call(absf(OptionsModel.volume_db(1.0)) < 0.001, "full volume is 0 dB")
    var floor_db := OptionsModel.volume_db(0.0)
    t.call(is_finite(floor_db) and floor_db < -70.0, "zero volume is a finite floor (~-80 dB)")

    var items := OptionsModel.flag_items({"debug_enabled": true, "skip_cutscenes": false})
    t.call(items.map(func(i): return i.id) == ["debug_enabled", "skip_cutscenes"], "flag order kept")
    t.call(items[1].key == "UI_FLAG_SKIP_CUTSCENES", "flag keys are UI_FLAG_<ID>")
    var flag_keys := ["UI_FLAG_DEBUG_ENABLED", "UI_FLAG_SKIP_CUTSCENES", "UI_FLAG_REDUCED_MOTION"]
    t.call(flag_keys.all(func(k): return csv.contains("\n" + k + ",")), "every flag key has a translation row")
