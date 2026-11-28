extends RefCounted
## Grade 02 (Hall) data: no visor gate (the visor carries over), CLEAR FLOOR is the
## last Dispatch step and the key, every effect names a known stat, every text key
## has a translation row, cutscene 2 follows.

func run(t: Callable) -> void:
    var def: GradeDef = load(GradeDef.PATH % 2)
    t.call(def != null and def.number == 2 and def.place == "Hall", "grade 02 loads")
    t.call(def.gate_upgrade == null and GradeState.new(def).visor_on, "no gate: the visor is on from the start")
    var steps := []
    for b in def.branches:
        steps.append_array(b.steps)
    var dispatch: BranchDef = def.branches.filter(func(b: BranchDef) -> bool: return b.title == "Dispatch")[0]
    t.call(dispatch.steps[-1] == def.key_upgrade and def.key_upgrade.is_key and def.key_upgrade.id == &"clear_floor",
        "CLEAR FLOOR is the last Dispatch step and the key upgrade")
    t.call(steps.filter(func(s: UpgradeDef) -> bool: return s.is_key).size() == 1, "one key upgrade")
    var unknown := []
    for s: UpgradeDef in steps:
        for e: StatEffect in s.effects:
            if not e.stat in GradeRules.STATS:
                unknown.append(e.stat)
    for k in def.base_stats:
        if not StringName(k) in GradeRules.STATS:
            unknown.append(k)
    t.call(unknown.is_empty(), "every stat is known %s" % [unknown])
    t.call(def.cutscene != null and def.cutscene.id == &"cutscene_02", "cutscene 2 follows")
    var csv := FileAccess.get_file_as_string("res://text/dialogue.csv")
    t.call(csv.contains("\nUPG_CLEAR_FLOOR_DESC,Dispatches everything on the floor.,"), "CLEAR FLOOR's catalog line")
    var keys := []
    for s: UpgradeDef in steps:
        keys.append_array([s.title, s.description])
    for v in def.beats.values():
        keys.append_array(Array(v))
    keys.append_array(["MGMT_2_2", "UI_SCAN", "UI_LANE_PREMIUM", "UI_LANE_STANDARD", "UI_LANE_CLEANING"])
    var missing := keys.filter(func(k: String) -> bool: return not csv.contains("\n" + k + ","))
    t.call(missing.is_empty(), "every text key has a CSV row %s" % [missing])
    t.call(Array(def.beats["start"]).any(func(k: String) -> bool: return k.begins_with("PATCH_2_1")), "PATCH is introduced at the start")
