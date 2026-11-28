class_name Offline
extends RefCounted
## Offline progress: rate * elapsed, capped. Kept small (glossary rule 19).

static func progress(rate_per_second: float, elapsed_s: float, cap_units: float) -> float:
    return minf(maxf(rate_per_second, 0.0) * maxf(elapsed_s, 0.0), cap_units)
