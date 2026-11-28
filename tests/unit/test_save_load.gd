extends RefCounted
## ProfileState round-trips through ResourceSaver/Loader (the core of SaveSystem).

func run(t: Callable) -> void:
    var p := ProfileState.new()
    p.grades_completed = 3
    p.found_secret(&"a")
    p.found_secret(&"b")
    var path := "user://test_profile.tres"
    ResourceSaver.save(p, path)
    var loaded: ProfileState = ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_IGNORE)
    t.call(loaded != null and loaded.grades_completed == 3, "grades_completed round-trips")
    t.call(loaded != null and loaded.secret_pieces.size() == 2, "secret pieces round-trip")
    DirAccess.remove_absolute(path)
