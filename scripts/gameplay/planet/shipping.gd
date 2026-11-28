extends Node
## Shipments under way (level-5-sheet.md): time passes for each (PlanetRules.advance;
## a disruption stops it); one that reaches the citadel is paid (its value less the
## route's cost, with the manual bonus, fixed when it was sent), counted for plans and
## the summary, and the first fires "first_delivery" (M5.2, PATCH 5.2). Trucks and
## ships come back by themselves.

var _g: Node

func setup(gameplay: Node) -> void:
    _g = gameplay

func _process(delta: float) -> void:
    if _g == null or _g.flow.locked:
        return
    for sh in PlanetRules.advance(_g.shift, delta):
        var pay: float = sh.pay
        _g.shift.tokens += pay
        _g.shift.dispatches += 1
        _g.shift.delivered += sh.count
        Sound.play(&"arrival_chime")
        _g.flow.say(tr("UI_DELIVERED").format({"n": sh.count, "payout": roundi(pay)}))
        _g.flow.on_dispatch({"containers": sh.count, "payout": pay})
        _g.flow.event("first_delivery")
