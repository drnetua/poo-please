class_name CutsceneDef
extends Resource
## A draft cutscene (mvp.md lists seven). Plays an AnimationPlayer track; skippable.

@export var id: StringName = &""
@export var title_key: StringName = &""      ## tr() key for the debug/menu label.
@export var animation: StringName = &""      ## AnimationPlayer animation to play.
@export var skippable: bool = true           ## Every draft cutscene can be skipped.
