extends RefCounted
## Every cue the code plays has a bank entry (unique ids, valid buses); the music cue
## is a tune on the Music bus. The list is mirrored from scripts/autoload/sound.gd.

func run(t: Callable) -> void:
    var bank: SoundBank = load("res://data/audio/sound_bank.tres")
    var src := FileAccess.get_file_as_string("res://scripts/autoload/sound.gd")
    var ids := []
    for c in bank.cues:
        ids.append(c.id)
    var used := []
    var m := RegEx.create_from_string("&\"([a-z_]+)\"")
    var cues_block := src.substr(src.find("const CUES"), src.find("]", src.find("const CUES")) - src.find("const CUES"))
    for r in m.search_all(cues_block):
        used.append(StringName(r.get_string(1)))
    t.call(used.size() >= 15, "the code's cue list is readable (%d)" % used.size())
    var missing := used.filter(func(u: StringName) -> bool: return not u in ids)
    t.call(missing.is_empty(), "every cue has a bank entry %s" % [missing])
    var uniq := {}
    for i in ids:
        uniq[i] = true
    t.call(uniq.size() == ids.size(), "cue ids are unique")
    t.call(bank.cues.all(func(c: SoundCue) -> bool: return c.bus in [&"SFX", &"Music"]), "every cue is on SFX or Music")
    var music := bank.get_cue(&"music_habitat")
    t.call(music != null and music.bus == &"Music" and not music.notes.is_empty(), "the habitat tune is music")
    var def: GradeDef = load(GradeDef.PATH % 1)
    var step_cues := []
    for b in def.branches:
        for s in b.steps:
            if s.cue != &"":
                step_cues.append(s.cue)
    t.call(step_cues.all(func(c: StringName) -> bool: return c in ids) and def.music in ids, "data cues exist")
