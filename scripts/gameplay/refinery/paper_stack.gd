extends Node3D
## The Refinery's papers on the lab bench (room W). Click to read the next sheet on the
## visor: routine forms, and one that is not a refinery document — a fragment of
## Lerato's note, in pencil (side-lines.md: the dark circle, piece 1 of 3; scene 3.7).
## Reading it records the secret piece in the profile (saved at once) and, the first
## time, plays PATCH 3.7. Children: "Sheet*" meshes, "Note" (the pencil sheet, shown
## on top while it is being read), an Area3D.

const SHEETS := ["FORM_R3", "FORM_R7", "FORM_R12", "NOTE_LERATO"]
const SECRET := &"lerato_note"
const PATCH_DELAY := 3.0

var _g: Node
var _next := 0

func setup(gameplay: Node) -> void:
    _g = gameplay
    add_to_group("paper_stack")
    $Note.visible = false

func on_press(_collider: Node, _point: Vector3) -> void:
    var key: String = SHEETS[_next]
    if not _g.flow.say(tr(key)):
        return
    _next = (_next + 1) % SHEETS.size()
    Sound.play(&"rustle")
    $Note.visible = key == "NOTE_LERATO"
    if key != "NOTE_LERATO":
        return
    EventLog.log_event("secret", {"piece": SECRET})
    if Game.profile != null:
        Game.profile.found_secret(SECRET)
    Game.save()
    if not _g.shift.seen.has("note"):
        get_tree().create_timer(PATCH_DELAY).timeout.connect(_g.flow.event.bind("note"))

func set_hover(on: bool, _collider: Node) -> void:
    Highlight.set_on(self, on)
