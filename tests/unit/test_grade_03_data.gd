extends RefCounted
## Grade 03 (Refinery) data: no visor gate, OPEN INTAKE is the last Intake step and the
## key with its catalog line, every stat is known, every text key has a row, the
## canon lines are verbatim, cutscene 3 follows.

func run(t: Callable) -> void:
    var def: GradeDef = load(GradeDef.PATH % 3)
    t.call(def != null and def.number == 3 and def.place == "Refinery", "grade 03 loads")
    t.call(def.gate_upgrade == null and GradeState.new(def).visor_on, "no gate: the visor is on")
    var steps := []
    for b in def.branches:
        steps.append_array(b.steps)
    var intake: BranchDef = def.branches.filter(func(b: BranchDef) -> bool: return b.title == "Intake")[0]
    t.call(intake.steps[-1] == def.key_upgrade and def.key_upgrade.id == &"open_intake" and def.key_upgrade.is_key,
        "OPEN INTAKE is the last Intake step and the key")
    t.call(steps.size() >= 36 and steps.size() <= 40, "36-40 purchases (%d)" % steps.size())
    var titles := def.branches.map(func(b: BranchDef) -> String: return b.title)
    t.call(titles == ["Intake", "Separation", "Extraction", "Resonance", "Cooling", "Stabilization", "Cell press", "Laboratory", "PATCH"],
        "the nine branches %s" % [titles])
    t.call(def.offline_model == RefineryOffline and def.plans.size() == 3 and GradeState.new(def).plans_issued, "offline rule and plans")
    var costly := steps.filter(func(s: UpgradeDef) -> bool: return s.cost >= def.key_upgrade.cost)
    t.call(costly == [def.key_upgrade], "the key is the most expensive buy")
    var unknown := []
    for s: UpgradeDef in steps:
        for e: StatEffect in s.effects:
            if not e.stat in GradeRules.STATS:
                unknown.append(e.stat)
    for k in def.base_stats:
        if not StringName(k) in GradeRules.STATS:
            unknown.append(k)
    t.call(unknown.is_empty(), "every stat is known %s" % [unknown])
    t.call(def.cutscene != null and def.cutscene.id == &"cutscene_03", "cutscene 3 follows")
    var csv := FileAccess.get_file_as_string("res://text/dialogue.csv")
    t.call(csv.contains("\nUPG_OPEN_INTAKE_DESC,Accepts any feedstock.,"), "OPEN INTAKE's catalog line")
    var keys := []
    for s: UpgradeDef in steps:
        keys.append_array([s.title, s.description])
    for v in def.beats.values():
        keys.append_array(Array(v))
    keys.append_array(["NOTE_LERATO", "FORM_R3", "FORM_R7", "FORM_R12", "PATCH_RUN_REPORT", "UI_ANALYSIS", "UI_FORECAST",
        "UI_OVERHEAT_IN", "UI_LEAK", "UI_LEAK_AUTO", "UI_PROCESS_BALANCED", "UI_PROCESS_FAST", "UI_PROCESS_PRECISION", "UI_OFFLINE_REFINERY"])
    keys.append_array(["MGMT_3_2", "MGMT_3_5", "UI_SAMPLE", "UI_RUN", "UI_HEAT", "UI_HEAT_NOMINAL", "UI_HEAT_HIGH", "UI_HEAT_OVERHEATED"])
    var missing := keys.filter(func(k: String) -> bool: return not csv.contains("\n" + k + ","))
    t.call(missing.is_empty(), "every text key has a CSV row %s" % [missing])
    t.call(csv.contains("\nMGMT_3_6_3,MANAGER IS CLASSIFIED AS FEEDSTOCK.,") and csv.contains("DESTINATION: HARBOR"),
        "canon classification and manifest")
    t.call(csv.contains("It has been close for a very long time.") and csv.contains("\nPATCH_3_7_1,That is not a refinery document.,"),
        "Lerato's note and PATCH 3.7 verbatim")
    for k in ["start", "first_cartridge", "first_cell", "key_bought", "bought_second_line", "bought_auto_tuning", "large_dispatch", "note"]:
        t.call(def.beats.has(k), "beat for %s" % k)
