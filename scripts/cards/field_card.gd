class_name FieldCard
extends BattleCard

enum Activation { MANUAL, RANDOM, GLOBAL, PRIORITY, CENTER }

const ICON_SIZE := 64
const ICON_COLUMNS := 5

@export var title_en: String
@export var title_pt_br: String
@export_multiline var description_en: String
@export_multiline var description_pt_br: String
## Horizontal class atlas, with one cell per rank.
@export var icon: Texture2D
@export var activation: Activation
@export var field_targets: Array[StringName]
@export_range(0.0, 100.0, 0.01) var arena_percent := 0.0
## Reference window from the specification. Each timed mechanic keeps its own duration.
@export var reference_duration_seconds := 0.0
@export var effects: Array[Dictionary]
@export var vfx: Array[Dictionary]
@export var visual_setup: Dictionary
@export var offensive := false

static var _icons_by_class_rank: Dictionary[StringName, AtlasTexture] = {}


func area_selection_color() -> Color:
	var support := false
	for effect in effects:
		if effect.kind in ["heal", "periodic_heal", "heal_per_hit", "attack_buff",
				"attack_speed_buff", "skill_cooldown_buff", "damage_reduction", "shield"]:
			support = true
			break
	if offensive:
		return Color(0.98, 0.75, 0.12, 0.18) if support else Color(0.9, 0.12, 0.12, 0.18)
	return Color(0.20, 0.83, 0.36, 0.18)


func area_effect_end() -> float:
	var end := 0.35
	for effect in effects:
		var kind: String = effect.kind
		if kind in ["periodic_damage", "periodic_heal"]:
			end = maxf(end, float(effect.pulse_count) * float(effect.pulse_interval_seconds))
		elif kind == "damage" and int(effect.get("wave_count", 1)) > 1:
			var timing := damage_wave_timing(effect)
			end = maxf(end, timing.x + (int(effect.wave_count) - 1) * timing.y)
	return end


## For approved cadence changes, derive hit timing from the configured visual sequence.
func damage_wave_timing(effect: Dictionary) -> Vector2:
	var first := float(effect.first_wave_seconds)
	var interval := float(effect.wave_interval_seconds)
	if not visual_setup.get("align_hits", false):
		return Vector2(first, interval)
	var lead := float(visual_setup.get("hit_lead", 0.0))
	var step: Array = visual_setup.get("step", [])
	var last := minf(reference_duration_seconds, lead + (int(visual_setup.count) - 1) * float(step[0]))
	first = maxf(first, lead)
	return Vector2(first, maxf(0.001, (last - first) / (int(effect.wave_count) - 1)))


func display_icon() -> AtlasTexture:
	if icon == null or rank < 1 or rank > ICON_COLUMNS:
		return null
	if icon.get_size() != Vector2(ICON_SIZE * ICON_COLUMNS, ICON_SIZE):
		return null
	var key := StringName("%s:%d" % [hero_id, rank])
	var cached: AtlasTexture = _icons_by_class_rank.get(key)
	if cached != null and cached.atlas == icon:
		return cached
	var region_texture := AtlasTexture.new()
	region_texture.atlas = icon
	region_texture.region = Rect2((rank - 1) * ICON_SIZE, 0, ICON_SIZE, ICON_SIZE)
	region_texture.filter_clip = true
	_icons_by_class_rank[key] = region_texture
	return region_texture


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

