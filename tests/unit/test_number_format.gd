extends RefCounted
## NumberFormat.short: K/M/B grouping for the visor balance.

func run(t: Callable) -> void:
    t.call(NumberFormat.short(5.0) == "5", "short(5) -> 5")
    t.call(NumberFormat.short(1500.0) == "1.5K", "short(1500) -> 1.5K")
    t.call(NumberFormat.short(2_000_000.0) == "2.0M", "short(2M) -> 2.0M")
    t.call(NumberFormat.short(-1500.0) == "-1.5K", "negative keeps sign")
