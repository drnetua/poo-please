class_name SaveSlot
extends Resource
## One save slot: the permanent profile plus a little metadata (SaveSystem).

@export var slot_index: int = 0
@export var profile: ProfileState
@export var saved_at: int = 0      ## Unix seconds of the last save.
@export var playtime: float = 0.0  ## Seconds played in this slot.
@export var last_grade: int = 1    ## Grade to resume on continue.
@export var shift: ShiftSave       ## The grade in progress (null = start it fresh).
