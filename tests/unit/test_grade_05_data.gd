extends RefCounted
## Grade 05 (Planet) data: no visor gate, FINAL ACCELERATION is the key, the last step
## of its branch and the most expensive buy, with its catalog line; every stat is
## known, every text key has a row, the canon lines are verbatim, cutscene 6 follows
## and cutscene 7 is the secret shot.

func run(t: Callable) -> void:
    var def: GradeDef = load(GradeDef.PATH % 5)
    t.call(def != null and def.number == 5 and def.place == "Planet" and def.rank == "Transport Dispatcher", "grade 05 loads")
    t.call(def.gate_upgrade == null and GradeState.new(def).visor_on, "no gate: the visor is on")
    var steps := []
    for b in def.branches:
        steps.append_array(b.steps)
    t.call(def.key_upgrade.id == &"final_acceleration" and def.key_upgrade.is_key
        and def.branches.any(func(b: BranchDef) -> bool: return b.steps[-1] == def.key_upgrade), "FINAL ACCELERATION is the key, last in its branch")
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
    t.call(def.cutscene != null and def.cutscene.id == &"cutscene_06", "cutscene 6 (the finale) follows")
    t.call(def.secret_cutscene != null and def.secret_cutscene.id == &"cutscene_07", "cutscene 7 is the secret shot")
    var csv := FileAccess.get_file_as_string("res://text/dialogue.csv")
    t.call(csv.contains("\nUPG_FINAL_ACCELERATION_DESC,Everything arrives at once.,"), "FINAL ACCELERATION's catalog line")
    var keys := []
    for s: UpgradeDef in steps:
        keys.append_array([s.title, s.description])
    for v in def.beats.values():
        keys.append_array(Array(v))
    keys.append_array(["UI_WAITING", "UI_NO_ROUTE", "UI_ROUTE_BUSY", "UI_ROUTE", "UI_LINK_HINT", "UI_LINK_ROAD", "UI_LINK_SEA", "UI_PLACE_WORKS",
        "UI_PLACE_PORT_N", "UI_PLACE_PORT_S", "UI_PLACE_CITADEL", "UI_MANIFEST", "UI_SIGN_FIRST", "UI_NOTHING_WAITING",
        "UI_FLEET_OUT", "UI_DELIVERED"])
    var missing := keys.filter(func(k: String) -> bool: return not csv.contains("\n" + k + ","))
    t.call(missing.is_empty(), "every text key has a CSV row %s" % [missing])
    t.call(def.beats.start[2] == "MGMT_PATH", "M5.1 ends with the sign-off")
    for line in ["\nMGMT_5_1_1,BALLAST RECEIVED.,", "\nMGMT_5_1_2,\"ASSIGNMENT: TRANSPORT DISPATCHER, GRADE 05.\",",
            "\nMGMT_5_2_1,THE HANDS WORK WELL.,", "\nMGMT_5_2_2,IT IS REMEMBERED.,",
            "\nMGMT_5_6_1,A SCHEDULED EVENT WILL OCCUR.,", "\nMGMT_5_6_2,NO ACTION IS REQUIRED.,",
            "\nPATCH_5_1_1,That is the sun.,", "\nPATCH_5_1_2,It is not painted.,",
            "\nPATCH_5_2_1,That is the tower. Everything goes there.,",
            "\nPATCH_5_2_2,Everything you collected. Everything anyone collected.,",
            "\nPATCH_5_2_3,I do not know what it does when it is finished.,"]:
        t.call(csv.contains(line), "canon line %s" % line.strip_edges())
    for k in ["start", "first_delivery", "key_bought"]:
        t.call(def.beats.has(k), "beat for %s" % k)
