extends RefCounted
## Grade 04 (Assembly Works) data: no visor gate, PERFECT BALANCE is the last Balancer
## step, the key and the most expensive buy, with its catalog line; every stat is
## known, every text key has a row, the canon lines are verbatim, cutscene 4 follows.

func run(t: Callable) -> void:
    var def: GradeDef = load(GradeDef.PATH % 4)
    t.call(def != null and def.number == 4 and def.place == "Assembly Works", "grade 04 loads")
    t.call(def.gate_upgrade == null and GradeState.new(def).visor_on, "no gate: the visor is on")
    var steps := []
    for b in def.branches:
        steps.append_array(b.steps)
    var bal: BranchDef = def.branches.filter(func(b: BranchDef) -> bool: return b.title == "Balancer")[0]
    t.call(bal.steps[-1] == def.key_upgrade and def.key_upgrade.id == &"perfect_balance" and def.key_upgrade.is_key,
        "PERFECT BALANCE is the last Balancer step and the key")
    t.call(steps.size() >= 36 and steps.size() <= 40, "36-40 purchases (%d)" % steps.size())
    var titles := def.branches.map(func(b: BranchDef) -> String: return b.title)
    t.call(titles == ["Intake", "Tester", "Sorting", "Frame", "Balancer", "Stand", "Dispatch", "PATCH"], "the eight branches %s" % [titles])
    t.call(def.offline_model == AssemblyOffline and def.plans.size() == 3 and GradeState.new(def).plans_issued, "offline rule and plans")
    var costly := steps.filter(func(s: UpgradeDef) -> bool: return s.cost >= def.key_upgrade.cost)
    t.call(costly == [def.key_upgrade], "the key is the most expensive buy")
    t.call(steps.any(func(s: UpgradeDef) -> bool: return s.id == &"frame_8"), "the 8-slot frame is in the catalog")
    var unknown := []
    for s: UpgradeDef in steps:
        for e: StatEffect in s.effects:
            if not e.stat in GradeRules.STATS:
                unknown.append(e.stat)
    for k in def.base_stats:
        if not StringName(k) in GradeRules.STATS:
            unknown.append(k)
    t.call(unknown.is_empty(), "every stat is known %s" % [unknown])
    t.call(def.cutscene != null and def.cutscene.id == &"cutscene_04", "cutscene 4 follows")
    var csv := FileAccess.get_file_as_string("res://text/dialogue.csv")
    t.call(csv.contains("\nUPG_PERFECT_BALANCE_DESC,Everything in the Works is brought level.,"), "PERFECT BALANCE's catalog line")
    var keys := []
    for s: UpgradeDef in steps:
        keys.append_array([s.title, s.description])
    for v in def.beats.values():
        keys.append_array(Array(v))
    keys.append_array(["MGMT_4_2", "UI_CELL", "UI_CELL_DEFECT", "UI_CELL_SOUND", "UI_CELL_DISCARDED", "UI_CELL_UNTESTED",
        "UI_BATTERY", "UI_TEST_PASSED", "UI_TEST_FAILED", "UI_FAULT", "UI_FAULT_AUTO", "UI_MACHINE_TESTER", "UI_MACHINE_BALANCER",
        "UI_MACHINE_STAND", "UI_OFFLINE_ASSEMBLY", "ARCHIVE_1", "ARCHIVE_2", "ARCHIVE_3", "ARCHIVE_NAV"])
    var missing := keys.filter(func(k: String) -> bool: return not csv.contains("\n" + k + ","))
    t.call(missing.is_empty(), "every text key has a CSV row %s" % [missing])
    t.call(def.beats.start[2] == "MGMT_PATH" and csv.contains("\nMGMT_PATH,THE PATH MUST BE COMPLETED.,"), "the new sign-off")
    for line in ["\nMGMT_4_1_1,FEEDSTOCK RECEIVED. YIELD: ONE DIRECTOR.,", "DESTINATION: TOWER",
            "\nMGMT_4_3_3,THERE IS MORE TO PREPARE THAN WE KNEW.,", "\nMGMT_4_4_2,A WEAK ONE BREAKS THE LINE.,",
            "\nMGMT_4_7_3,DIRECTOR IS CLASSIFIED AS BALLAST.,", "\nMGMT_4_7_4,NO LIST IS PROJECTED.,",
            "\nPATCH_4_1_1,It is clean here.,", "\nPATCH_4_3_2,Thirty-two aboard. Fifteen lived.,",
            "\nPATCH_4_5_3,Nobody alive was there when it was a promise.,", "\nPATCH_4_9_3,I can swim. Briefly.,",
            "\nMGMT_4_5_2,ASKING IS HEAVY.,", "\nMGMT_4_6_2,THE ANCESTORS HEARD.,", "\nPATCH_4_4_3,The archive calls this the Gift.,",
            "\nPATCH_4_6_3,You can say no to a teacher.,", "\nPATCH_4_7_1,A navigation entry. It has no destination.,",
            "I have not put it away.", "\nPATCH_4_8_3,It has never been opened.,"]:
        t.call(csv.contains(line), "canon line %s" % line.strip_edges())
    for k in ["start", "first_battery", "first_failure", "bought_frame_8", "bought_frame_16", "bought_frame_32",
            "bought_auto_passports", "archive_nav", "key_bought"]:
        t.call(def.beats.has(k), "beat for %s" % k)
