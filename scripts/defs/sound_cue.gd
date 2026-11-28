class_name SoundCue
extends Resource
## One named sound (style-and-music.md). Plays `stream` when the author has provided
## a file; until then ToneSynth makes a placeholder from the synth fields.

@export var id: StringName = &""
@export var stream: AudioStream          ## The real sound; null = placeholder.
@export var bus: StringName = &"SFX"
@export var volume_db: float = 0.0
@export_group("Placeholder synth")
@export var hz: float = 440.0            ## Start pitch (0 = pure noise).
@export var seconds: float = 0.2
@export var sweep: float = 0.0           ## Pitch change over the sound (-0.5 = falls by half).
@export var noise: float = 0.0           ## 0 = pure tone, 1 = pure noise.
@export var notes: PackedFloat32Array = PackedFloat32Array()   ## A looping tune instead (Hz per beat).
@export var bpm: float = 120.0
