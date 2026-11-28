extends RefCounted
## Grade 01 data sanity: one key upgrade (last Tray step), the visor gates the
## catalog, the chosen box size, every text key has a translation row.

func run(t: Callable) -> void:
    var def: GradeDef = load(GradeDef.PATH % 1)
    t.call(def != null and def.product != null and def.source != null, "grade 01 loads with product and source")
    var steps := []
    for b in def.branches:
        steps.append_array(b.steps)
    var keys := steps.filter(func(s: UpgradeDef) -> bool: return s.is_key)
    t.call(keys.size() == 1 and keys[0] == def.key_upgrade, "exactly one key upgrade, set as key_upgrade")
    var tray: BranchDef = def.branches.filter(func(b: BranchDef) -> bool: return b.title == "Tray")[0]
    t.call(tray.steps[-1] == def.key_upgrade, "the key upgrade is the last Tray step")
    t.call(def.gate_upgrade == def.branches[0].steps[0], "the visor gate is the first step of the first branch")
    t.call(def.box_capacity == 5, "starting box capacity is 5 (placeholder)")
    t.call(RoomNav.sides_of(def).size() == 3 and not GameEnums.Compass.S in RoomNav.sides_of(def), "rooms N, E, W; no S")
    var ids := {}
    for s: UpgradeDef in steps:
        ids[s.id] = true
    t.call(ids.size() == steps.size(), "step ids are unique")

    var csv := FileAccess.get_file_as_string("res://text/dialogue.csv")
    var text_keys := []
    for s: UpgradeDef in steps:
        text_keys.append_array([s.title, s.description])
    for k in def.beats.values():
        text_keys.append_array(Array(k))
    text_keys.append_array(def.crayons.values())
    text_keys.append_array(["MGMT_1_5", "UI_DELIVERY", "UI_READINGS", String(def.cutscene.end_key)])
    var missing := text_keys.filter(func(k: String) -> bool: return not csv.contains("\n" + k + ","))
    t.call(missing.is_empty(), "every text key has a CSV row %s" % [missing])
