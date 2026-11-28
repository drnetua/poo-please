class_name PieceState
extends RefCounted
## One collected unit (a sample in Grade 01): fixed quality, cleanable contamination,
## and a volume that scales its payout (level-1-room.md: piece properties).

const QUALITY_SPREAD := 0.1
const VOLUME_MIN := 0.8
const VOLUME_MAX := 1.2

var quality: float = 0.0        ## 0..1, fixed at birth; higher is better.
var contamination: float = 0.0  ## 0..1, lowered by shaking; higher is worse.
var volume: float = 1.0

static func roll(rng: RandomNumberGenerator, quality_mean: float, start_contamination: float,
        spread: float = QUALITY_SPREAD) -> PieceState:
    var p := PieceState.new()
    p.quality = clampf(quality_mean + rng.randf_range(-spread, spread), 0.0, 1.0)
    p.contamination = clampf(start_contamination, 0.0, 1.0)
    p.volume = rng.randf_range(VOLUME_MIN, VOLUME_MAX)
    return p
