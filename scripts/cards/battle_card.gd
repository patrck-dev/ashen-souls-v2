class_name BattleCard
extends Resource

enum Target { ENEMY_AREA, HERO, TOWER }

@export var id: StringName
@export var title_key: StringName
@export var description_key: StringName
@export_group("Coleção")
@export var hero_id: StringName
@export_range(0, 5, 1) var rank := 0
@export var unlock_stage: StringName
@export_range(-1, 31, 1) var art_slot := -1
@export_group("Combate")
@export_range(1, 10) var cost := 1
@export var target := Target.ENEMY_AREA
@export_range(1.0, 200.0, 1.0) var amount := 4.0
@export_range(5.0, 180.0, 1.0) var radius := 65.0


func display_title() -> String:
	return tr(title_key)


func display_description() -> String:
	if not description_key.is_empty():
		return tr(description_key)
	match target:
		Target.ENEMY_AREA:
			return tr("THEME_DAMAGE") % [amount, radius]
		Target.HERO:
			return tr("THEME_HEAL") % amount
		Target.TOWER:
			return tr("THEME_REPAIR") % amount
	return ""


func is_offensive() -> bool:
	return target == Target.ENEMY_AREA
