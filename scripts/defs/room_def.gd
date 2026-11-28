class_name RoomDef
extends Resource
## One view of the workstation (glossary: Room, rules 4-6).

@export var title: String = ""
@export var side: GameEnums.Compass = GameEnums.Compass.N
@export var role: GameEnums.RoomRole = GameEnums.RoomRole.WORK
