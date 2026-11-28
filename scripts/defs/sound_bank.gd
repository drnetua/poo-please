class_name SoundBank
extends Resource
## All sound cues by id (data/audio/sound_bank.tres).

@export var cues: Array[SoundCue] = []

func get_cue(id: StringName) -> SoundCue:
    for c in cues:
        if c.id == id:
            return c
    return null
