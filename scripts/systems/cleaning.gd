class_name Cleaning
extends RefCounted
## Shaking a held piece knocks litter off (lowers contamination only). Shaking too
## hard for too long breaks it (level-1-room.md; thresholds are placeholders, RF:42).
## `shake` is mouse speed in screen heights per second.

const CLEAN_PER_SHAKE := 0.1    ## Contamination removed per (screen height of shaking) at rate 1.
const BREAK_SPEED := 9.0        ## Default speed above which a piece strains (skills raise it)...
const BREAK_AFTER := 0.35       ## ...and breaks after this many seconds of strain.
const BREAK_DIRT := 0.3         ## Contamination added when broken fragments fall back.

## Advance one frame. `strain` is the caller's running over-speed time; returns the
## new strain, or -1.0 when the piece broke this frame (already re-dirtied).
static func step(piece: PieceState, shake: float, delta: float, rate: float, strain: float,
        break_speed: float = BREAK_SPEED) -> float:
    piece.contamination = maxf(0.0, piece.contamination - shake * delta * CLEAN_PER_SHAKE * rate)
    if shake <= break_speed:
        return 0.0
    strain += delta
    if strain < BREAK_AFTER:
        return strain
    piece.contamination = minf(1.0, piece.contamination + BREAK_DIRT)
    return -1.0
