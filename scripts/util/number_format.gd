class_name NumberFormat
extends RefCounted
## Token / balance formatter. GDScript floats are 64-bit, so no big-number
## type is needed (glossary) -- only this K/M/B... short form for the visor.

const SUFFIXES := ["", "K", "M", "B", "T", "Qa", "Qi"]

static func short(value: float) -> String:
    var sign_str := "-" if value < 0.0 else ""
    var v := absf(value)
    var tier := 0
    while v >= 1000.0 and tier < SUFFIXES.size() - 1:
        v /= 1000.0
        tier += 1
    if tier == 0:
        return sign_str + str(int(round(v)))
    return "%s%.1f%s" % [sign_str, v, SUFFIXES[tier]]
