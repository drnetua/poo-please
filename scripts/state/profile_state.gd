class_name ProfileState
extends Resource
## Permanent state across grades (glossary: ProfileState). Saved to user://.

@export var grades_completed: int = 0
@export var shift_counts: Dictionary = {}          ## grade number -> times played.
@export var scenes_seen: Array[StringName] = []
@export var secret_pieces: Array[StringName] = []  ## The dark-circle pieces.

func mark_scene(id: StringName) -> void:
    if id not in scenes_seen:
        scenes_seen.append(id)

func found_secret(id: StringName) -> void:
    if id not in secret_pieces:
        secret_pieces.append(id)

func secret_complete() -> bool:
    return secret_pieces.size() >= 3  ## All three pieces unlock cutscene 7.
