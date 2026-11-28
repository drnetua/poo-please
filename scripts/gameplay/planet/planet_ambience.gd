extends Node
## The Planet's sound outside the window (style-and-music.md: wind, gulls, waves, a
## port): a gull every GULL seconds or so, a gust of wind now and then. Silent while
## the flow is locked (the confession, the ending).

const GULL := Vector2(7.0, 18.0)
const WIND := Vector2(10.0, 25.0)

var _g: Node
var _rng := RandomNumberGenerator.new()
var _gull := 3.0
var _wind := 6.0

func setup(gameplay: Node) -> void:
    _g = gameplay
    _rng.randomize()

func _process(delta: float) -> void:
    if _g == null or _g.flow.locked:
        return
    _gull -= delta
    _wind -= delta
    if _gull <= 0.0:
        _gull = _rng.randf_range(GULL.x, GULL.y)
        Sound.play(&"gull")
    if _wind <= 0.0:
        _wind = _rng.randf_range(WIND.x, WIND.y)
        Sound.play(&"wind")
