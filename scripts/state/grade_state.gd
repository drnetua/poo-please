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
var cells: Array[Dictionary] = []   ## Assembly: cells on the rack (AssemblyRules cell dicts).
var frame: Array[Dictionary] = []   ## Assembly: the frame's slots in line order; {} = empty.
var tester: Dictionary = {}         ## Assembly: the cell on the tester.
var held: Dictionary = {}           ## Assembly: the cell in hand (saved back onto the rack).
var stand := &""                    ## Assembly: "", testing, passed, sealed (not saved: back to N).
var waiting := 0                    ## Planet: batteries waiting at the Works.
var links_on: Dictionary = {}       ## Planet: board link id -> true when its switch is lit.
var shipments: Array[Dictionary] = []   ## Planet: shipments under way (PlanetRules shipment dicts).
var disruptions: Array[Dictionary] = []  ## Planet: storms, road works, congested ports (PlanetNetwork).
var delivered := 0                       ## Planet: batteries delivered this shift.
var broken := &""                        ## Planet: truck, ship or crane down (not saved: fixed on resume).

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
    s.cells = pack_cells(cells + ([held] if not held.is_empty() else []))
    s.frame = pack_cells(frame)
    s.tester = pack_cells([tester] if not tester.is_empty() else [])
    s.waiting = waiting
    for id in links_on:
        if links_on[id]:
            s.links_on.append(String(id))
    for sh in shipments:
        s.shipments.append(sh.duplicate(true))
    for d in disruptions:
        s.disruptions.append(d.duplicate(true))
    s.delivered = delivered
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
    g.cells.assign(unpack_cells(s.cells))
    g.frame.assign(unpack_cells(s.frame))
    var t := unpack_cells(s.tester)
    g.tester = t[0] if not t.is_empty() else {}
    g.waiting = s.waiting
    for id in s.links_on:
        g.links_on[StringName(id)] = true
    for sh in s.shipments:
        g.shipments.append(sh.duplicate(true))
    for d in s.disruptions:
        g.disruptions.append(d.duplicate(true))
    g.delivered = s.delivered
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

## Assembly cells as [charge, cls, defect, tested, checked] quintuples; {} (an empty
## frame slot) as charge -1.
static func pack_cells(list: Array) -> PackedFloat32Array:
    var out := PackedFloat32Array()
    for c in list:
        if c.is_empty():
            out.append_array([-1.0, 0.0, 0.0, 0.0, 0.0])
        else:
            out.append_array([c.charge, c.cls, float(c.defect), float(c.tested), float(c.checked)])
    return out

static func unpack_cells(packed: PackedFloat32Array) -> Array:
    var out := []
    for i in range(0, packed.size() - 4, 5):
        if packed[i] < 0.0:
            out.append({})
        else:
            out.append({"charge": packed[i], "cls": int(packed[i + 1]), "defect": packed[i + 2] > 0.5,
                "tested": packed[i + 3] > 0.5, "checked": packed[i + 4] > 0.5})
    return out
