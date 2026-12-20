class_name StageDefinition
extends Resource

@export var id: StringName
@export var waves: Array[WaveDefinition]
@export_range(0.5, 30.0, 0.1) var intermission_seconds := 4.0
@export_range(0.0, 5.0, 0.05) var hero_hp_per_second := 0.35

@export var boss_id: StringName

## Opt-in: scheduled enemies must all be defeated before advancing.
@export var kill_driven := false

## Zero preserves legacy roster rules.
@export_range(0, 3) var hero_limit := 0
@export var recruit_candidates: Array[HeroConfig] = []
