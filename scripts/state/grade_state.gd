class_name GradeState
extends RefCounted
## Mutable state of the current shift. Reset every grade (glossary rule 1).

var def: GradeDef
var tokens: float = 0.0
var box: Array[PieceState] = []   ## Collected, not yet handed in.
var visor_on: bool = false   ## HUD appears only after the visor is bought (rule 13).
var bought: Dictionary = {}  ## UpgradeDef.id -> true.

## Unsold product on hand (pieces in the box).
var stock: int:
    get:
        return box.size()

func _init(grade_def: GradeDef = null) -> void:
    def = grade_def

func has(upgrade: UpgradeDef) -> bool:
    return bought.has(upgrade.id)

func can_buy(upgrade: UpgradeDef) -> bool:
    return not has(upgrade) and tokens >= upgrade.cost

func buy(upgrade: UpgradeDef) -> bool:
    if not can_buy(upgrade):
        return false
    tokens -= upgrade.cost
    bought[upgrade.id] = true
    if def != null and def.gate_upgrade == upgrade:
        visor_on = true
    return true
