extends Node3D
## The cleaning line (room N): one container at a time, clean_time seconds each.
## Cleaning lowers contamination only (HallRules.clean), then the container goes back
## to the start of the belt. Child "Lamp" lights while it works.

var busy_cleaning := false
var queue: Array[PieceState] = []
var _g: Node

func setup(gameplay: Node) -> void:
    _g = gameplay
    add_to_group("cleaner")
    $Lamp.visible = false

func accept(piece: PieceState) -> void:
    queue.append(piece)

func _process(_delta: float) -> void:
    if _g == null or busy_cleaning or queue.is_empty():
        return
    busy_cleaning = true
    $Lamp.visible = true
    var piece: PieceState = queue.pop_front()
    get_tree().create_timer(GradeRules.value(_g.shift, &"clean_time", 4.0)).timeout.connect(func() -> void:
        HallRules.clean(piece, _g.shift)
        get_tree().get_first_node_in_group("belt").spawn(piece)
        busy_cleaning = false
        $Lamp.visible = false)
