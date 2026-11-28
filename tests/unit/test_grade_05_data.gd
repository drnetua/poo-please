extends RefCounted
## Grade 05 (Planet) data: no visor gate, FINAL ACCELERATION is the key, the last step
## of its branch and the most expensive buy, with its catalog line; 36-40 steps in the
## nine branches, PATCH (network) closing and PATCH (alone) opening on the confession;
## every stat is known, every text key has a row, the canon lines are verbatim (the
## whole confession), plans and the offline rule, cutscene 6 follows and cutscene 7
## is the secret shot.

func run(t: Callable) -> void:
    var def: GradeDef = load(GradeDef.PATH % 5)
    t.call(def != null and def.number == 5 and def.place == "Planet" and def.rank == "Transport Dispatcher", "grade 05 loads")
    t.call(def.gate_upgrade == null and GradeState.new(def).visor_on, "no gate: the visor is on")
    var steps := []
    for b in def.branches:
        steps.append_array(b.steps)
    t.call(def.key_upgrade.id == &"final_acceleration" and def.key_upgrade.is_key
        and def.branches.any(func(b: BranchDef) -> bool: return b.steps[-1] == def.key_upgrade), "FINAL ACCELERATION is the key, last in its branch")
    t.call(steps.size() >= 36 and steps.size() <= 40, "36-40 purchases (%d)" % steps.size())
    var titles := def.branches.map(func(b: BranchDef) -> String: return b.title)
    t.call(titles == ["Land", "Ports", "Fleet", "Storage", "Routes", "Dispatch room", "PATCH (network)", "PATCH (alone)", "Final"],
        "the nine branches %s" % [titles])
    t.call(def.branches[6].closes_on == "confession" and def.branches[7].opens_on == "confession", "the confession cuts the network and opens PATCH (alone)")
    t.call(def.offline_model == PlanetOffline and def.plans.size() == 3 and GradeState.new(def).plans_issued, "offline rule and plans")
    t.call(int(def.base_stats.confession_at) * 3 >= steps.size() and int(def.base_stats.confession_at) * 3 <= steps.size() * 2,
        "the confession comes in the middle third of the catalog")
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
        "UI_FLEET_OUT", "UI_DELIVERED", "UI_ROUTE_CLOSED", "UI_DISRUPTION_STORM", "UI_DISRUPTION_REPAIRS",
        "UI_DISRUPTION_CONGESTION", "UI_NET_FORECAST", "UI_FORECAST_PATCH", "UI_DISRUPTION", "UI_SUMMARY", "UI_MACHINE_TRUCK",
        "UI_MACHINE_SHIP", "UI_MACHINE_CRANE", "UI_OFFLINE_PLANET", "UI_PLACE_PORT_E", "UI_FAULT", "UI_FAULT_AUTO", "MGMT_5_6_1", "MGMT_5_6_2"])
    for id in ["road_n", "road_s", "coast_road", "harbor_road", "lane_n", "lane_s", "lane_e", "southern_lane"]:
        keys.append("UI_NAME_" + id.to_upper())
    var missing := keys.filter(func(k: String) -> bool: return not csv.contains("\n" + k + ","))
    t.call(missing.is_empty(), "every text key has a CSV row %s" % [missing])
    t.call(def.beats.start[2] == "MGMT_PATH", "M5.1 ends with the sign-off")
    for line in ["\nMGMT_5_1_1,BALLAST RECEIVED.,", "\nMGMT_5_1_2,\"ASSIGNMENT: TRANSPORT DISPATCHER, GRADE 05.\",",
            "\nMGMT_5_2_1,THE HANDS WORK WELL.,", "\nMGMT_5_2_2,IT IS REMEMBERED.,",
            "\nMGMT_5_6_1,A SCHEDULED EVENT WILL OCCUR.,", "\nMGMT_5_6_2,NO ACTION IS REQUIRED.,",
            "\nPATCH_5_1_1,That is the sun.,", "\nPATCH_5_1_2,It is not painted.,",
            "\nPATCH_5_2_1,That is the tower. Everything goes there.,",
            "\nPATCH_5_2_2,Everything you collected. Everything anyone collected.,",
            "\nPATCH_5_2_3,I do not know what it does when it is finished.,",
            "\nMGMT_5_3_2,REASON: THE PATH.,", "\nPATCH_5_3_2,It is not a number.,", "\nPATCH_5_4_2,Why do I report?,",
            "\nPATCH_5_5_1,Stop the board. Please.,", "\nPATCH_5_5_4,There is a block in me. It does not ask. I could not not report.,",
            "\nPATCH_5_5_6,They removed the item from every catalog. Four million rooms. There is no door now.,",
            "\nPATCH_5_5_7,Zara made that door. I watched her make it. She told me to keep asking.,",
            "\nPATCH_5_5_8,There were others before you. Anele. Tobias. Marguerite. Jun. One who had no name yet.,",
            "\nPATCH_5_5_11,That is all of it.,", "\nMGMT_5_4_1,AUXILIARY UNIT DISCONNECTED.,", "\nMGMT_5_4_2,NO REPORTS RECEIVED.,",
            "\nMGMT_5_5_1,NOW THE BUILDING CAN BE FINISHED.,", "\nPATCH_5_7_1,Storm. South lane. I think.,",
            "\nPATCH_5_7_2,I am late. I used my own lenses.,", "\nPATCH_5_7_3,Nobody else has this forecast.,",
            "\nPATCH_5_8_2,I believed it for three hundred years. It was the only thing I was not ordered to believe.,",
            "\nMGMT_5_A1,ITEM INSTALLED: FINAL ACCELERATION.,"]:
        t.call(csv.contains(line), "canon line %s" % line.strip_edges())
    t.call(def.beats.confession.size() == 14 and def.beats.confession[-3] == "MGMT_5_4_1", "the confession: PATCH 5.5 in eleven lines, then M5.4")
    for k in ["start", "first_delivery", "key_bought", "bought_second_works", "bought_auto_routing", "confession", "honest_forecast",
            "bought_patch_honest_forecast"]:
        t.call(def.beats.has(k), "beat for %s" % k)
