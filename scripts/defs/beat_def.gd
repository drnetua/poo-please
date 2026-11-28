class_name BeatDef
extends Resource
## A unit of visor text: a message, a PATCH report, or a story scene (rules 13-14).

@export var id: StringName = &""
@export var speaker: GameEnums.Speaker = GameEnums.Speaker.NONE
@export var kind: GameEnums.BeatKind = GameEnums.BeatKind.MESSAGE
@export_multiline var text: String = ""
