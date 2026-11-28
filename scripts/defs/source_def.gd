class_name SourceDef
extends Resource
## The previous link as a supplier with parameters (glossary: Source, rule 7).

@export var inflow: float = 0.0         ## Units arriving per cycle.
@export_range(0.0, 1.0) var quality: float = 1.0        ## Higher is better.
@export_range(0.0, 0.5) var quality_spread: float = 0.1 ## +- around the mean, per unit.
@export_range(0.0, 1.0) var contamination: float = 0.0  ## Higher is worse.
