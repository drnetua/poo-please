extends GradeEnding
## FINAL ACCELERATION in the room: cutscenes.md §6, Part A (A1–A7). The rest of the
## finale is cutscene 6. On the key line and after it:
## - MGMT_5_A1  "ITEM INSTALLED: FINAL ACCELERATION." The camera turns to the board by
##              itself (GradeEnding.begin); every marker starts toward the citadel at
##              once, in a stream, and the tune speeds up (A2–A3)
## - then       the balance climbs; the view pushes in on it (A4); the digits blur and
##              lock one at a time, left to right, with six heavy clunks: 999999 (A5);
##              a slot-machine win, the number flashing (A6); the win cuts off
##              mid-jingle, silence, the number just sits there (A7)
## - then       M5.6 on the visor, black, the cutscene 6 card. No cat here: she flies
##              in the cutscene.
## Siblings used: "Board" (Places, Markers).

const TARGET := "999999"
const STREAM := 36

var _race: Array = []   ## {node, from, t, time}

func _init() -> void:
    keeps_music = true
var _started := false
var _rng := RandomNumberGenerator.new()

func on_line(id: StringName) -> void:
    if id == &"MGMT_5_A1":
        _race_start()

func finish() -> void:
    if not _started:
        _race_start()
    await _part_a()
    for key in ["MGMT_5_6_1", "MGMT_5_6_2"]:
        _g.visor.show_message(tr(key))
        if Game.profile != null:
            Game.profile.mark_scene(StringName(key))
        await _wait(3.0)
    _g.visor.show_message("")
    await fade()

func _race_start() -> void:
    _started = true
    _rng.randomize()
    Sound.music_speed(1.5, 3.0)
    var board: Node3D = get_parent().get_node("Board")
    for i in STREAM:
        var m := MeshInstance3D.new()
        var s := SphereMesh.new()
        s.radius = 0.015
        s.height = 0.03
        var mat := StandardMaterial3D.new()
        mat.albedo_color = Color(1.0, 0.75, 0.3)
        mat.emission_enabled = true
        mat.emission = mat.albedo_color
        s.material = mat
        m.mesh = s
        board.get_node("Markers").add_child(m)
        _race.append({"node": m, "from": _start(), "t": -_rng.randf() * 2.0, "time": _rng.randf_range(1.2, 2.5)})

func _start() -> Vector3:
    return Vector3(_rng.randf_range(-0.7, 0.3), 0.02, _rng.randf_range(-0.32, 0.05))

func _process(delta: float) -> void:
    var to: Vector3 = get_parent().get_node("Board/Places/citadel").position + Vector3(0, 0.02, 0)
    for r in _race:
        r.t += delta
        if r.t >= r.time:   # arrived: another one starts out
            r.t = 0.0
            r.from = _start()
        r.node.visible = r.t >= 0.0
        r.node.position = r.from.lerp(to, clampf(r.t / r.time, 0.0, 1.0))

func _part_a() -> void:
    await _wait(2.0)
    Sound.music_speed(2.0, 2.0)   # the rhythm doubles, then doubles again
    var start := Game.shift.tokens
    var climb := create_tween()
    climb.tween_method(func(v: float) -> void: Game.shift.tokens = v, start, 999999.0, 5.0)
    await _wait(2.5)
    var label: Label = _g.visor.balance_label()   # the view pushes in on the balance
    create_tween().tween_property(label, "scale", Vector2(4.0, 4.0), 2.5).set_trans(Tween.TRANS_SINE)
    Sound.play(&"whoosh")
    var t := 0.0
    while t < 3.0:   # the digits blur
        _g.visor.balance_text = _blur(0)
        await get_tree().process_frame
        t += get_process_delta_time()
    for i in TARGET.length():   # and lock, left to right
        Sound.play(&"clunk")
        var lock := 0.0
        while lock < 0.55:
            _g.visor.balance_text = _blur(i + 1)
            await get_tree().process_frame
            lock += get_process_delta_time()
    _g.visor.balance_text = TARGET
    Sound.music(&"slot_win")   # the only cheerful sound since Grade 01
    t = 0.0
    while t < 5.0:
        label.modulate.a = 1.0 if fmod(t, 0.4) < 0.25 else 0.35
        await get_tree().process_frame
        t += get_process_delta_time()
    label.modulate.a = 1.0
    Sound.stop_music(0.05)   # cut off mid-jingle
    await _wait(3.0)

## The number with its first `locked` digits fixed and the rest spinning.
func _blur(locked: int) -> String:
    var out := TARGET.left(locked)
    for i in TARGET.length() - locked:
        out += str(_rng.randi() % 10)
    return out

func _wait(seconds: float) -> void:
    await get_tree().create_timer(seconds).timeout
