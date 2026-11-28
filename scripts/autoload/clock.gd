extends Node
## Idle tick with a debug time scale, and offline-elapsed on load. Autoload "Clock".

signal tick(delta: float)

const MAX_OFFLINE_S := 3600.0  ## Offline progress stays small (glossary rule 19).

var time_scale: float = 1.0

func _process(delta: float) -> void:
    tick.emit(delta * time_scale)

func offline_seconds(saved_at: int) -> float:
    if saved_at <= 0:
        return 0.0
    var elapsed := float(Time.get_unix_time_from_system()) - float(saved_at)
    return clampf(elapsed, 0.0, MAX_OFFLINE_S)
