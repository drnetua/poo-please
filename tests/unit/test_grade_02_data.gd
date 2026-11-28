extends RefCounted
## Grade 02 (Hall) data: no visor gate (the visor carries over), CLEAR FLOOR is the
## last Dispatch step and the key, every effect names a known stat, every text key
## has a translation row, cutscene 2 follows; the full catalog (36-40 steps, the seven
## branches of level-2-hall.md), plans from the start, every scene trigger has its beat.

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
    t.call(steps.size() >= 36 and steps.size() <= 40, "36-40 purchases (%d)" % steps.size())
    var titles := def.branches.map(func(b: BranchDef) -> String: return b.title)
    t.call(titles == ["Habitats", "Belt", "Inspection", "Sorting", "Cleaning", "Dispatch", "PATCH"], "the seven branches %s" % [titles])
    var costly := steps.filter(func(s: UpgradeDef) -> bool: return s.cost >= def.key_upgrade.cost)
    t.call(costly == [def.key_upgrade], "CLEAR FLOOR is the most expensive buy")
    for k in ["first_repair", "bought_habitats_8", "bought_sort_auto", "bought_habitats_16", "plan_done", "card"]:
        t.call(def.beats.has(k), "beat for %s" % k)
    t.call(GradeState.new(def).plans_issued and def.plans.size() == 3, "plans are issued from the start")
    t.call(def.plans[0].bonus == 60.0, "the first plan pays 60 (M2.4: BONUS AWARDED: 60 TOKENS.)")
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
    keys.append_array(["MGMT_2_2", "MGMT_2_6", "UI_SCAN", "UI_SCAN_AUTO", "UI_LANE_PREMIUM", "UI_LANE_STANDARD",
        "UI_LANE_CLEANING", "UI_JAM", "UI_JAM_AUTO", "UI_DIAG", "PATCH_REPORT", "UI_OFFLINE_HALL"])
    for v in ["UI_NECK_JAM", "UI_NECK_DISPATCH", "UI_NECK_CLEANING", "UI_NECK_INSPECTION", "UI_NECK_INFLOW", "UI_NECK_NONE"]:
        keys.append(v)
    var missing := keys.filter(func(k: String) -> bool: return not csv.contains("\n" + k + ","))
    t.call(missing.is_empty(), "every text key has a CSV row %s" % [missing])
    t.call(Array(def.beats["start"]).any(func(k: String) -> bool: return k.begins_with("PATCH_2_1")), "PATCH is introduced at the start")
