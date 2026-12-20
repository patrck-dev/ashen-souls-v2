extends BaseButton

const Front := preload("res://assets/runtime/cards/card_front.png")
const Back := preload("res://assets/runtime/cards/card_back.png")
const Atlas := preload("res://assets/runtime/cards/cards-illustrations.png")
const EnergyBadge := preload("res://assets/runtime/cards/energy-bg.png")
const TitleFont := preload("res://assets/runtime/ui/fonts/Cinzel.ttf")
const BodyFont := preload("res://assets/runtime/ui/fonts/Alegreya.ttf")
const PixelArt := preload("res://scripts/ui/card_pixel_art.gdshader")
const Style: SoulCardStyle = preload("res://data/ui/soul_card_style.tres")

static var _energy_font: FontVariation

var slot: int
var definition: BattleCard
var drag_enabled := false
var visual: Control
var glow: Panel
var front: Control
var back: TextureRect
var base_scale := Vector2.ONE
var _title: Label
var _description: Label
var _cost: Label
var _illustration: TextureRect
var _hover: Tween
var hand_mode := false
var hand_angle := 0.0
var hand_home := Vector2.ZERO


func build(compact: bool, display_scale := 0.0, collection_typography := false) -> void:
	var face_size := Style.face_size()
	var zoom := display_scale if display_scale > 0.0 else (0.30 if compact else 1.0)
	custom_minimum_size = face_size * zoom
	base_scale = custom_minimum_size / face_size
	size = custom_minimum_size
	mouse_default_cursor_shape = CURSOR_POINTING_HAND
	texture_filter = TEXTURE_FILTER_NEAREST
	visual = Control.new()
	visual.mouse_filter = MOUSE_FILTER_IGNORE
	visual.size = face_size
	visual.pivot_offset = face_size * 0.5
	add_child(visual)
	front = Control.new()
	front.size = face_size
	front.mouse_filter = MOUSE_FILTER_IGNORE
	visual.add_child(front)
	glow = Panel.new()
	glow.size = face_size
	glow.mouse_filter = MOUSE_FILTER_IGNORE
	var rim := StyleBoxFlat.new()
	rim.bg_color = Color("#e1a7467d")
	rim.set_border_width_all(2)
	rim.set_corner_radius_all(11)
	rim.border_color = Color("#e9b669")
	rim.shadow_color = Color("#e1a7467d")
	rim.shadow_size = 4
	glow.add_theme_stylebox_override("panel", rim)
	glow.modulate.a = 0.0
	front.add_child(glow)
	_texture(front, Front, Rect2(Vector2.ZERO, face_size))
	var title_region := Style.title_region
	var illustration_region := Style.illustration_region
	if compact:
		title_region = Rect2(0.0, 0.06, 1.0, 0.29)
		illustration_region = Rect2(0.0, 0.39, 1.0, 0.43)
	var energy_rect := Rect2(6, 6, 46, 46)
	var title_rect := _region(title_region)
	title_rect.position.y = maxf(title_rect.position.y, energy_rect.end.y)
	_illustration = _texture(front, null, _region(illustration_region))
	_title = _label(title_rect, TitleFont, 30 if compact else Style.title_font_size, Color("#f5deb0"))
	_title.add_theme_constant_override("line_spacing", -5)
	if collection_typography:
		_title.add_theme_font_override("font", preload("res://assets/runtime/ui/fonts/NotoSans.ttf"))
		_title.texture_filter = TEXTURE_FILTER_LINEAR
	if not compact:
		_description = _label(_region(Style.description_region), BodyFont, Style.body_font_size, Color("#f0e6d4"))
	var energy_background := _texture(front, EnergyBadge, energy_rect.grow(4.0))
	energy_background.texture_filter = TEXTURE_FILTER_LINEAR
	if _energy_font == null:
		_energy_font = FontVariation.new()
		_energy_font.base_font = preload("res://assets/runtime/ui/fonts/NotoSans.ttf")
		_energy_font.variation_embolden = 0.8
	_cost = _label(energy_rect, _energy_font, 24, Color.WHITE)
	_cost.texture_filter = TEXTURE_FILTER_LINEAR
	back = _texture(visual, Back, Rect2(Vector2.ZERO, face_size))
	show_front(compact)
	_center_art()
	resized.connect(_center_art)
	mouse_entered.connect(_highlight.bind(true))
	mouse_exited.connect(_highlight.bind(false))
	focus_entered.connect(_highlight.bind(true))
	focus_exited.connect(_highlight.bind(false))


func set_card(card: BattleCard) -> void:
	if definition == card:
		return
	definition = card
	var title := card.display_title()
	_title.text = title
	tooltip_text = card.display_description()
	if _description != null:
		_description.text = tooltip_text
	_cost.text = str(card.cost)
	_illustration.texture = _art_for(card)
	if card is FieldCard:
		_illustration.material = null
		return
	var pixel_material := ShaderMaterial.new()
	pixel_material.shader = PixelArt
	var atlas := _illustration.texture as AtlasTexture
	if atlas != null:
		var bounds := atlas.region
		var source_size := atlas.atlas.get_size()
		var lower := bounds.position / source_size
		var upper := bounds.end / source_size
		pixel_material.set_shader_parameter("source_bounds", Vector4(lower.x, lower.y, upper.x, upper.y))
	_illustration.material = null if hand_mode else pixel_material


func build_hand() -> void:
	hand_mode = true
	build(false, 0.55, true)
	texture_filter = TEXTURE_FILTER_LINEAR
	mouse_filter = MOUSE_FILTER_IGNORE
	focus_mode = FOCUS_NONE
	_title.add_theme_font_size_override("font_size", 26)
	_description.add_theme_font_override("font", preload("res://assets/runtime/ui/fonts/NotoSans.ttf"))
	_description.add_theme_font_size_override("font_size", 19)
	_description.hide()
	var soft := StyleBoxFlat.new()
	soft.bg_color = Color(0, 0, 0, 0)
	soft.shadow_color = Color(1.0, 0.76, 0.28, 0.07)
	soft.shadow_size = 1
	soft.set_corner_radius_all(12)
	# Keep the shadow inside the PNG padding around the visible frame.
	var face_size := Style.face_size()
	glow.position = face_size * Vector2(0.035, 0.04)
	glow.size = face_size * Vector2(0.93, 0.92)
	glow.add_theme_stylebox_override("panel", soft)
	glow.show()
	show_front(true)


func hand_contains(point: Vector2) -> bool:
	return Rect2(Vector2.ZERO, visual.size).has_point(visual.get_global_transform_with_canvas().affine_inverse() * point)


func hand_pose(active: bool, immediate := false) -> void:
	stop_highlight()
	z_index = 50 if active else slot
	_description.visible = active
	var target_scale := Vector2.ONE * (0.70 if active else 0.55)
	var target_position := hand_home
	if active:
		target_position.y = -size.y * 0.5 - visual.size.y * 0.70 * 0.5 - 6.0
	var target_angle := 0.0 if active else hand_angle
	if immediate:
		position = target_position
		visual.rotation = target_angle
		visual.scale = target_scale
		glow.modulate.a = 0.0
		return
	_hover = create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_hover.tween_property(self, "position", target_position, 0.19)
	_hover.tween_property(visual, "rotation", target_angle, 0.19)
	_hover.tween_property(visual, "scale", target_scale, 0.19)
	_hover.tween_property(glow, "modulate:a", 1.0 if active else 0.0, 0.19)


func aim_pose(viewport_width: float, immediate := false) -> void:
	stop_highlight()
	z_index = 60
	_description.show()
	glow.modulate.a = 0.0
	var zoom := 0.65
	var destination := Vector2(viewport_width * 0.5 - size.x * 0.5 - visual.size.x * zoom * 0.5 - 12.0,
		-size.y * 0.5 - visual.size.y * zoom * 0.5 - 8.0)
	if immediate:
		position = destination
		visual.rotation = 0.0
		visual.scale = Vector2.ONE * zoom
		return
	_hover = create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_hover.tween_property(self, "position", destination, 0.24)
	_hover.tween_property(visual, "rotation", 0.0, 0.24)
	_hover.tween_property(visual, "scale", Vector2.ONE * zoom, 0.24)


func show_front(value: bool) -> void:
	front.visible = value
	back.visible = not value


func stop_highlight() -> void:
	if _hover != null and _hover.is_valid():
		_hover.kill()


func burn() -> void:
	var ashes := AshenBurn.new()
	visual.add_child(ashes)
	ashes.capture(front, Style)


func _center_art() -> void:
	visual.position = (size - visual.size) * 0.5
	visual.scale = base_scale


func _highlight(active: bool) -> void:
	if hand_mode or disabled or not front.visible:
		return
	stop_highlight()
	z_index = 1 if active else 0
	_hover = create_tween().set_parallel().set_trans(Style.interaction_curve as Tween.TransitionType)
	_hover.tween_property(visual, "scale", base_scale * (Style.hover_scale if active else 1.0), Style.hover_duration)
	var centered := (size - visual.size) * 0.5
	_hover.tween_property(visual, "position", centered - Vector2(0, Style.hover_lift if active else 0.0), Style.hover_duration)
	_hover.tween_property(glow, "modulate:a", 1.0 if active else 0.0, Style.hover_duration)


func _art_for(card: BattleCard) -> Texture2D:
	if card is FieldCard:
		return card.display_icon()
	if card is CompositionCard:
		return card.hero_class.texture
	var index := 13
	match card.target:
		BattleCard.Target.HERO: index = 6
		BattleCard.Target.TOWER: index = 10
	if card.art_slot >= 0:
		index = card.art_slot
	var art := AtlasTexture.new()
	art.atlas = Atlas
	art.region = Rect2(Vector2(index % 4, index >> 2) * 64, Vector2(64, 64))
	art.filter_clip = true
	return art


func _region(ratio: Rect2) -> Rect2:
	var inside := Style.face_size() - Style.inner_margin * 2.0
	return Rect2(Style.inner_margin + ratio.position * inside, ratio.size * inside)


func _label(rect: Rect2, font: Font, font_size: int, tint: Color) -> Label:
	var item := Label.new()
	item.mouse_filter = MOUSE_FILTER_IGNORE
	item.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	item.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	item.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	item.add_theme_font_override("font", font)
	item.add_theme_font_size_override("font_size", font_size)
	item.add_theme_color_override("font_color", tint)
	item.position = rect.position
	item.size = rect.size
	front.add_child(item)
	return item


func _texture(parent: Control, asset: Texture2D, rect: Rect2) -> TextureRect:
	var item := TextureRect.new()
	item.texture = asset
	item.mouse_filter = MOUSE_FILTER_IGNORE
	item.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	item.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	item.position = rect.position
	item.size = rect.size
	parent.add_child(item)
	return item
