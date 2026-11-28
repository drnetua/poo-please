class_name HallTally
extends RefCounted
## PATCH's shift report (level-2-hall.md): what passed through the Hall since the last
## report — flow, rejects (containers dispatched in the wrong crate), downtime (jammed
## seconds). The player reads it to decide what to buy; "the same summary goes upward".

var seconds := 0.0
var released := 0
var rejects := 0
var downtime := 0.0
var crates := 0
var tokens := 0.0

func add_crate(report: Dictionary, payout: float) -> void:
    crates += 1
    rejects += int(report.misfit)
    tokens += payout

## The report's numbers, rounded for the visor; with `reset`, a new period starts.
func summary(reset: bool = true) -> Dictionary:
    var out := {"flow": snappedf(released / maxf(seconds / 60.0, 0.01), 0.1), "rejects": rejects,
        "downtime": roundi(downtime), "crates": crates, "tokens": roundi(tokens)}
    if not reset:
        return out
    seconds = 0.0
    released = 0
    rejects = 0
    downtime = 0.0
    crates = 0
    tokens = 0.0
    return out
