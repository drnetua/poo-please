extends Node3D
## The circle on the dispatch board (side-lines.md: the dark circle, piece 3 of 3): a
## place in the southern ocean that every route goes around, marked with a ring the
## way a child might mark the place on a map where something ought to be. Nothing
## explains it. Clicking it records the secret piece in the profile (saved at once)
## with one quiet sound; nothing shows on the visor. Children: the ring meshes and an
## Area3D.

const SECRET := &"dispatch_circle"

var _g: Node

func setup(gameplay: Node) -> void:
    _g = gameplay

func on_press(_collider: Node, _point: Vector3) -> void:
    Sound.play(&"scratch")
    if Game.profile == null or SECRET in Game.profile.secret_pieces:
        return
    EventLog.log_event("secret", {"piece": SECRET})
    Game.profile.found_secret(SECRET)
    Game.save()

func set_hover(on: bool, _collider: Node) -> void:
    Highlight.set_on(self, on)
