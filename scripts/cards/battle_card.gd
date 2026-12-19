class_name BattleCard
extends Resource

enum Target { ENEMY_AREA, HERO, TOWER }

@export var id: StringName
@export var title_key: StringName
@export var description_key: StringName
@export_range(1, 10) var cost := 1
@export var target := Target.ENEMY_AREA
@export_range(1.0, 200.0, 1.0) var amount := 4.0
@export_range(5.0, 180.0, 1.0) var radius := 65.0


func display_title() -> String:
	return tr(title_key)
