extends Node
## PATCH's confession (cutscenes.md §5, patch-scenes.md 5.5–5.6; level-5-planet.md):
## once `confession_at` steps are bought, play pauses at the next quiet moment and the
## "confession" beat plays click by click (GradeFlow.stage), staged on its lines:
## - start          the board dims, markers stop, the music loses its rhythm
## - PATCH_5_5_2    PATCH turns to the player; the cat climbs down and sits apart
## - PATCH_5_5_7    (the door) his blue lens drifts to the window; back on the next line
## - MGMT_5_4_1     the forecast and summary panels go dark, one after the other
## - after          play resumes; a storm is already on the south lane, unwarned
## The network is cut (PlanetNetwork.confessed). When the honest forecast is bought
## the network is restored (M5.5, PATCH 5.8 beat) and the tune comes back.
## Siblings used: "Board", "Patch/Body" (+ "Cat", "CatHead", "LensBlue"), "CatSpot",
## "NetworkPanels", "Board/Weather".

const BROKEN_MUSIC := &"music_planet_broken"

var _g: Node
var _staging := false

func setup(gameplay: Node) -> void:
    _g = gameplay
    _g.shop.purchased.connect(_on_purchased)
    if PlanetNetwork.confessed(_g.shift):
        _cat_down.call_deferred(0.0)   # no reparenting inside setup
        if not PlanetNetwork.restored(_g.shift):
            Sound.music.call_deferred(BROKEN_MUSIC)   # after the flow starts the grade's tune

func _process(_delta: float) -> void:
    if _g == null or _staging or _g.flow.locked or _g.flow.talking() or PlanetNetwork.confessed(_g.shift):
        return
    if _g.shift.bought.size() >= int(GradeRules.value(_g.shift, &"confession_at", 18.0)):
        _confess()

func _confess() -> void:
    _staging = true
    _g.flow.line.connect(_on_line)
    get_parent().get_node("Board").dim(true)
    Sound.music(BROKEN_MUSIC)
    await _g.flow.stage("confession")
    _g.flow.line.disconnect(_on_line)
    get_parent().get_node("Board").dim(false)
    get_parent().get_node("Board/Weather").strike(&"storm", &"lane_s")
    _staging = false

func _on_line(id: StringName) -> void:
    var body: Node3D = get_parent().get_node("Patch/Body")
    match id:
        &"PATCH_5_5_2":
            create_tween().tween_property(body, "rotation_degrees:y", 35.0, 1.2)   # toward the player
            _cat_down(1.5)
        &"PATCH_5_5_7":
            create_tween().tween_property(body.get_node("LensBlue"), "position:x", 0.075, 1.0)
        &"PATCH_5_5_8":
            create_tween().tween_property(body.get_node("LensBlue"), "position:x", 0.05, 0.6)
        &"MGMT_5_4_1":
            get_parent().get_node("NetworkPanels").go_dark()

## The cat climbs down from his casing and sits apart, on the table ("CatSpot"); she
## stays there when he rolls off to a repair.
func _cat_down(seconds: float) -> void:
    var spot: Node3D = get_parent().get_node("CatSpot")
    for n in ["Cat", "CatHead"]:
        var part := get_parent().get_node_or_null("Patch/Body/" + n) as Node3D
        if part == null:
            continue
        part.reparent(spot)
        var at := Vector3(0.09, 0.02, 0) if n == "CatHead" else Vector3.ZERO
        if seconds <= 0.0:
            part.position = at
        else:
            create_tween().tween_property(part, "position", at, seconds).set_trans(Tween.TRANS_SINE)

func _on_purchased(step: UpgradeDef) -> void:
    if step.effects.any(func(e: StatEffect) -> bool: return e.stat == &"honest_forecast"):
        Sound.music(_g.shift.def.music)   # the rhythm comes back, simpler
