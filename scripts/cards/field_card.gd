class_name FieldCard
extends BattleCard

enum Activation { MANUAL, RANDOM, GLOBAL, PRIORITY }

@export var title_en: String
@export var title_pt_br: String
@export_multiline var description_en: String
@export_multiline var description_pt_br: String
@export var icon: Texture2D
@export var activation: Activation
@export var field_targets: Array[StringName]
@export_range(0, 100, 1) var arena_percent := 0
## Reference window from the specification. Each timed mechanic keeps its own duration.
@export var reference_duration_seconds := 0.0
@export var effects: Array[Dictionary]
@export var vfx: Array[Dictionary]
@export var offensive := false


func display_title() -> String:
	return _localized(title_en, title_pt_br)


func display_description() -> String:
	return _localized(description_en, description_pt_br)


func is_offensive() -> bool:
	return offensive


func _localized(english: String, portuguese: String) -> String:
	if TranslationServer.get_locale().replace("-", "_") == "pt_BR" and not portuguese.is_empty():
		return portuguese
	return english

