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
var crates: Dictionary = {}  ## Hall: lane StringName -> Array[PieceState] in that lane's crate.
var sealed: Dictionary = {}  ## Hall: lane StringName -> true when its crate is sealed.
var dispatches := 0          ## Hall / Refinery: crates or racks dispatched this shift.
var rack: Array[int] = []    ## Refinery: classes of the cells on the rack (0 C, 1 B, 2 A).
var cartridges: Array[Dictionary] = []   ## Refinery: run output waiting at E, {seed, purity}.
var hopper := 0              ## Refinery: crates waiting in the hopper.

## Unsold product on hand (pieces in the box).
var stock: int:
    get:
        return box.size()

func _init(grade_def: GradeDef = null) -> void:
    def = grade_def
    # The visor stays with the player for the whole game (glossary): a grade without
    # a gate step starts with the HUD on.
    visor_on = def != null and def.gate_upgrade == null
    plans_issued = visor_on and not def.plans.is_empty()   # plans come with the visor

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
    for lane in crates:
        var packed := PackedFloat32Array()
        for p in crates[lane]:
            packed.append_array([p.quality, p.contamination, p.volume])
        s.crates[String(lane)] = packed
    for lane in sealed:
        s.sealed.append(String(lane))
    s.dispatches = dispatches
    s.rack = PackedInt32Array(rack)
    for c in cartridges:
        s.cartridges.append_array([c.seed, c.purity])
    s.hopper = hopper
    return s

static func from_save(grade_def: GradeDef, s: ShiftSave) -> GradeState:
    var g := GradeState.new(grade_def)
    g.tokens = s.tokens
    for id in s.bought:
        g.bought[id] = true
    g.visor_on = grade_def.gate_upgrade == null or g.has(grade_def.gate_upgrade)
    g.box.assign(_unpack(s.box))
    for lane in s.crates:
        var pieces: Array[PieceState] = []
        pieces.assign(_unpack(s.crates[lane]))
        g.crates[StringName(lane)] = pieces
    for lane in s.sealed:
        g.sealed[StringName(lane)] = true
    g.dispatches = s.dispatches
    g.rack.assign(Array(s.rack))
    for i in range(0, s.cartridges.size() - 1, 2):
        g.cartridges.append({"seed": s.cartridges[i], "purity": s.cartridges[i + 1]})
    g.hopper = s.hopper
    g.plans_issued = s.plans_issued
    g.plan_round = s.plan_round
    g.plan_units = s.plan_units
    g.arm_wind = s.arm_wind
    for e in s.seen:
        g.seen[e] = true
    return g

static func _unpack(packed: PackedFloat32Array) -> Array:
    var out := []
    for i in range(0, packed.size() - 2, 3):
        var p := PieceState.new()
        p.quality = packed[i]
        p.contamination = packed[i + 1]
        p.volume = packed[i + 2]
        out.append(p)
    return out
