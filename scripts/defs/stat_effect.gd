class_name StatEffect
extends Resource
## One stat change made by an upgrade step, applied by GradeRules in branch order.

enum Mode { SET, ADD, MUL }

@export var stat: StringName = &""
@export var value: float = 0.0
@export var mode: Mode = Mode.SET
