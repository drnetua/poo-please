extends Node3D
## The FORECAST and SUMMARY panels at the board's edge (cutscenes.md §5, shot 6). Each
## lights once its PATCH step is bought; at the confession they go dark, one after
## the other with a soft click, and stay dark until PATCH's own forecast and hand log
## light them again (PlanetNetwork). Children: "Forecast", "Summary" (each with a
## "Lamp" MeshInstance3D).

var _g: Node
var _dark_until := 0.0   ## While the go_dark() clicks play, the panels stay as they were.

func setup(gameplay: Node) -> void:
    _g = gameplay

## The two panels go dark one after another (the confession).
func go_dark() -> void:
    _dark_until = 1e9
    for n in [$Forecast, $Summary]:
        Sound.play(&"click_test")
        _lamp(n, false)
        await get_tree().create_timer(0.7).timeout
    _dark_until = 0.0

func _process(_delta: float) -> void:
    if _g == null or _dark_until > 0.0 or _g.flow.locked:   # during the confession they hold until M5.4
        return
    var s: GradeState = _g.shift
    _lamp($Forecast, PlanetNetwork.forecast_lead(s) > 0.0)
    _lamp($Summary, PlanetNetwork.summary_on(s))

func _lamp(panel: Node3D, on: bool) -> void:
    var mat: StandardMaterial3D = panel.get_node("Lamp").mesh.material
    mat.emission_enabled = true
    mat.emission = Color(0.3, 0.9, 1.0) if on else Color.BLACK
    mat.albedo_color = Color(0.3, 0.9, 1.0) if on else Color(0.15, 0.16, 0.18)
