class_name WaveEntry
extends Resource

enum Sector { TOP, LEFT, RIGHT }

@export_range(0.0, 120.0, 0.1) var at_seconds := 0.0
@export var sector := Sector.TOP
@export_range(1, 20) var count := 4

## Empty ID preserves the legacy rotating pool.
@export var species_id: StringName = &""
