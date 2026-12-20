class_name FieldCard
extends BattleCard

enum Activation { MANUAL, RANDOM, GLOBAL, PRIORITY }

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
@export_range(0, 100, 1) var arena_percent := 0
## Reference window from the specification. Each timed mechanic keeps its own duration.
@export var reference_duration_seconds := 0.0
@export var effects: Array[Dictionary]
@export var vfx: Array[Dictionary]
@export var offensive := false

static var _icons_by_class_rank: Dictionary[StringName, AtlasTexture] = {}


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

