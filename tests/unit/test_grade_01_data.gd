extends RefCounted
## Grade 01 data sanity: the doc's branch sizes (46 steps), one key upgrade (last Tray
## step), the visor gates the catalog, the chosen box size, every effect names a known
## stat, plans present, and every text key has a translation row.

const SIZES := {"Visor & skills": 10, "Hand & scoops": 6, "Filler": 4, "Food": 4,
    "Toys": 10, "Box": 4, "Tray": 6, "Automation": 2}

func run(t: Callable) -> void:
    var def: GradeDef = load(GradeDef.PATH % 1)
    t.call(def != null and def.product != null and def.source != null, "grade 01 loads with product and source")
    var sizes := {}
    var steps := []
    for b in def.branches:
        sizes[b.title] = b.steps.size()
        steps.append_array(b.steps)
    t.call(sizes == SIZES and steps.size() == 46, "branch sizes follow level-1-room.md (%s)" % [sizes])
    var keys := steps.filter(func(s: UpgradeDef) -> bool: return s.is_key)
    t.call(keys.size() == 1 and keys[0] == def.key_upgrade, "exactly one key upgrade, set as key_upgrade")
    var tray: BranchDef = def.branches.filter(func(b: BranchDef) -> bool: return b.title == "Tray")[0]
    t.call(tray.steps[-1] == def.key_upgrade, "the key upgrade is the last Tray step")
    t.call(def.gate_upgrade == def.branches[0].steps[0], "the visor gate is the first step of the first branch")
    t.call(def.box_capacity == 5, "starting box capacity is 5 (placeholder)")
    t.call(RoomNav.sides_of(def).size() == 3 and not GameEnums.Compass.S in RoomNav.sides_of(def), "rooms N, E, W; no S")
    var ids := {}
    var unknown := []
    for s: UpgradeDef in steps:
        ids[s.id] = true
        for e: StatEffect in s.effects:
            if not e.stat in GradeRules.STATS:
                unknown.append(e.stat)
    t.call(ids.size() == steps.size(), "step ids are unique")
    t.call(unknown.is_empty(), "every effect names a known stat %s" % [unknown])
    t.call(def.plans.size() == 3 and def.plans[0].units < def.plans[2].units, "three plans, rising")
    t.call(def.beats.has("bought_tray_2") and def.beats.has("bought_box_12"), "M1.7 and M1.8 are keyed to purchases")
    var hatch := steps.filter(func(s: UpgradeDef) -> bool: return s.via_hatch).map(func(s: UpgradeDef) -> String: return String(s.id))
    t.call(hatch == ["visor", "gloves", "scoop_1", "scoop_2", "scoop_3", "scoop_4", "scoop_5"], "hand tools come through the hatch")
    var tints := []
    for s: UpgradeDef in steps:
        for e: StatEffect in s.effects:
            if e.stat == &"sand_tint":
                tints.append(int(e.value))
    t.call(tints.size() == 4 and tints.all(func(i: int) -> bool: return i > 0 and i < def.sand_colors.size()), "each filler tints the sand from the palette")
    var grow := tray.steps.filter(func(s: UpgradeDef) -> bool:
        return s.effects.any(func(e: StatEffect) -> bool: return e.stat == &"tray_scale"))
    t.call(grow.size() == 5, "every tray step (not the key) makes the tray bigger")

    var csv := FileAccess.get_file_as_string("res://text/dialogue.csv")
    var text_keys := []
    for s: UpgradeDef in steps:
        text_keys.append_array([s.title, s.description])
    for k in def.beats.values():
        text_keys.append_array(Array(k))
    text_keys.append_array(def.crayons.values())
    for p in def.plans:
        text_keys.append(p.title)
    text_keys.append_array(["MGMT_1_5", "UI_DELIVERY", "UI_READINGS", "UI_PLAN", "UI_PLAN_DONE",
        "UI_BOX_MONITOR", "UI_ESTIMATE", "UI_QC", "UI_ARM", "UI_OFFLINE", "UI_DELIVERY_READY",
        "CRAYON_SUN", "CRAYON_CLOUD", "CRAYON_CAT", String(def.cutscene.end_key)])
    var missing := text_keys.filter(func(k: String) -> bool: return not csv.contains("\n" + k + ","))
    t.call(missing.is_empty(), "every text key has a CSV row %s" % [missing])
