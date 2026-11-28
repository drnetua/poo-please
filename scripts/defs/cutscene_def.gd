class_name CutsceneDef
extends Resource
## A draft cutscene (mvp.md lists seven). Plays an AnimationPlayer track; skippable.

const PATH := "res://data/cutscenes/cutscene_%02d.tres"   ## % cutscene number (1-7).
const COUNT := 7

@export var id: StringName = &""
@export var title_key: StringName = &""      ## tr() key for the debug/menu label.
@export var animation: StringName = &""      ## AnimationPlayer animation to play.
@export var skippable: bool = true           ## Every draft cutscene can be skipped.
@export var end_key: StringName = &""        ## Optional line shown after it, white on black.
