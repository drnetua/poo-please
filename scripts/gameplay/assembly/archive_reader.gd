extends Node3D
## The Deep Archive reader in room W (level-4-assembly.md; PATCH 4.1: "This place gives
## me access to an archive."). Click to read the next record on the visor: old entries,
## and one navigation entry with no destination — Tarek's line "I have not put it
## away." (side-lines.md: the dark circle, piece 2 of 3; scene 4.7). Reading it records
## the secret piece in the profile (saved at once) and, the first time, plays PATCH 4.7.
## Children: "Reel0", "Reel1" (turn while reading), an Area3D.

const RECORDS := ["ARCHIVE_1", "ARCHIVE_2", "ARCHIVE_3", "ARCHIVE_NAV"]
const SECRET := &"tarek_line"
const PATCH_DELAY := 3.0

var _g: Node
var _next := 0

func setup(gameplay: Node) -> void:
    _g = gameplay
    add_to_group("archive_reader")

func on_press(_collider: Node, _point: Vector3) -> void:
    var key: String = RECORDS[_next]
    if not _g.flow.say(tr(key)):
        return
    _next = (_next + 1) % RECORDS.size()
    Sound.play(&"tracks")
    for r in [$Reel0, $Reel1]:
        create_tween().tween_property(r, "rotation_degrees:x", r.rotation_degrees.x + 360.0, 0.6)
    if key != "ARCHIVE_NAV":
        return
    EventLog.log_event("secret", {"piece": SECRET})
    if Game.profile != null:
        Game.profile.found_secret(SECRET)
    Game.save()
    if not _g.shift.seen.has("archive_nav"):
        get_tree().create_timer(PATCH_DELAY).timeout.connect(_g.flow.event.bind("archive_nav"))

func set_hover(on: bool, _collider: Node) -> void:
    Highlight.set_on(self, on)
