class_name GradeState
extends RefCounted
## Mutable state of the current shift. Reset every grade (glossary rule 1); saved
## mid-shift as a ShiftSave so Continue resumes it.

var def: GradeDef
var tokens: float = 0.0
var box: Array[PieceState] = []   ## Collected, not yet handed in.
var visor_on: bool = false   ## HUD appears only after the visor is bought (rule 13).
var bought: Dictionary = {}  ## UpgradeDef.id -> true.
var plans_issued := false
var plan_round := 0          ## Completed plan rounds (each next one is bigger).
var plan_units := 0          ## Units handed in during the current round.
var arm_wind := 0.0          ## Seconds the robotic arm will still run.
var seen: Dictionary = {}    ## One-time events already fired (crayons, lines).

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

func to_save() -> ShiftSave:
    var s := ShiftSave.new()
    s.grade = def.number
    s.tokens = tokens
    for id in bought:
        s.bought.append(StringName(id))
    for p in box:
        s.box.append_array([p.quality, p.contamination, p.volume])
    s.plans_issued = plans_issued
    s.plan_round = plan_round
    s.plan_units = plan_units
    s.arm_wind = arm_wind
    for e in seen:
        s.seen.append(String(e))
    return s

static func from_save(grade_def: GradeDef, s: ShiftSave) -> GradeState:
    var g := GradeState.new(grade_def)
    g.tokens = s.tokens
    for id in s.bought:
        g.bought[id] = true
    g.visor_on = grade_def.gate_upgrade != null and g.has(grade_def.gate_upgrade)
    for i in range(0, s.box.size() - 2, 3):
        var p := PieceState.new()
        p.quality = s.box[i]
        p.contamination = s.box[i + 1]
        p.volume = s.box[i + 2]
        g.box.append(p)
    g.plans_issued = s.plans_issued
    g.plan_round = s.plan_round
    g.plan_units = s.plan_units
    g.arm_wind = s.arm_wind
    for e in s.seen:
        g.seen[e] = true
    return g
