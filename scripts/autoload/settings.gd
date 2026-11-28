extends Node
## Audio levels and game flags, persisted to user://settings.cfg. Autoload "Settings".

const PATH := "user://settings.cfg"
const BUSES := ["Master", "Music", "SFX"]

var _volumes := {"Master": 0.0, "Music": 1.0, "SFX": 1.0}   ## Sound starts off (author's choice); Options turns it up.
var flags := {"debug_enabled": true, "skip_cutscenes": false, "reduced_motion": false}
var resolution: Vector2i = DisplayModel.MIN_SIZE   ## Windowed size; ignored in fullscreen.
var fullscreen := false

func _ready() -> void:
    _load()
    for bus in BUSES:
        _apply_volume(bus)
    _apply_display()

func get_volume(bus: String) -> float:
    return _volumes.get(bus, 1.0)

func set_volume(bus: String, value: float) -> void:
    _volumes[bus] = clampf(value, 0.0, 1.0)
    _apply_volume(bus)
    _save()

func set_flag(flag: String, value: bool) -> void:
    flags[flag] = value
    _save()

func set_resolution(size: Vector2i) -> void:
    resolution = size
    _apply_display()
    _save()

func set_fullscreen(on: bool) -> void:
    fullscreen = on
    _apply_display()
    _save()

## Resolutions offered on the screen the window is currently on.
func available_resolutions() -> Array:
    var screen := DisplayServer.window_get_current_screen()
    return DisplayModel.available(DisplayServer.screen_get_size(screen))

## Enforce the 1280x720 minimum, then go fullscreen or size + centre the window.
func _apply_display() -> void:
    var win := get_window()
    win.min_size = DisplayModel.MIN_SIZE
    if fullscreen:
        win.mode = Window.MODE_FULLSCREEN
        return
    win.mode = Window.MODE_WINDOWED
    var screen := DisplayServer.window_get_current_screen()
    var screen_size := DisplayServer.screen_get_size(screen)
    win.size = DisplayModel.pick(resolution, DisplayModel.available(screen_size))
    win.position = DisplayServer.screen_get_position(screen) + (screen_size - win.size) / 2

func _apply_volume(bus: String) -> void:
    var idx := AudioServer.get_bus_index(bus)
    if idx < 0:
        return
    var v: float = _volumes[bus]
    AudioServer.set_bus_mute(idx, OptionsModel.muted(v))
    AudioServer.set_bus_volume_db(idx, OptionsModel.volume_db(v))

func _save() -> void:
    var cfg := ConfigFile.new()
    for bus in BUSES:
        cfg.set_value("audio", bus, _volumes[bus])
    for flag in flags:
        cfg.set_value("flags", flag, flags[flag])
    cfg.set_value("display", "resolution", resolution)
    cfg.set_value("display", "fullscreen", fullscreen)
    cfg.save(PATH)

func _load() -> void:
    var cfg := ConfigFile.new()
    if cfg.load(PATH) != OK:
        return
    for bus in BUSES:
        _volumes[bus] = cfg.get_value("audio", bus, _volumes[bus])
    for flag in flags.keys():
        flags[flag] = cfg.get_value("flags", flag, flags[flag])
    resolution = cfg.get_value("display", "resolution", resolution)
    fullscreen = cfg.get_value("display", "fullscreen", fullscreen)
