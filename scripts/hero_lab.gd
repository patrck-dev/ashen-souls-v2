extends "res://scripts/field_card_combat.gd"

signal exit_requested

const ReferenceStage: StageDefinition = preload("res://data/stages/first_stage.tres")
const FieldCatalog := preload("res://scripts/cards/collection_catalog.gd")
const Bosses := preload("res://scripts/stages/boss_catalog.gd")
const CardView := preload("res://scripts/cards/card_button.gd")
const CardRanks := ["I", "II", "III", "IV", "V"]

@export_range(2, 24, 1) var group_size := 8
@export_range(18.0, 180.0, 1.0) var spawn_distance := 36.0

var classes: Array[HeroConfig] = []
var _selected_class := 0
var _rank := 1
var _mode := BattleHero.TestMode.MANUAL
var _show_geometry := true
var _show_primary := false
var _attributes: Label
var _message: Label
var _mode_picker: OptionButton
var _class_picker: OptionButton
var _species_picker: OptionButton
var _readout_left: float
var _support_dummy: BattleHero
var _card_testing := false
var _card_grade: OptionButton
var _card_preview: CardView
var _card_description: Label
var _card_readout: Label
var _setup_hp: SpinBox
var _tower_vulnerable := false
var _tower_texture: Texture2D
var _tower_sprite_position: Vector2
var _tower_sprite_offset: Vector2
var _tower_collision_layer: int


func _ready() -> void:
	if classes.is_empty():
		for id in FieldCatalog.Classes:
			classes.append(load("res://data/heroes/%s.tres" % id) as HeroConfig)
	if not classes.is_empty():
		protagonist = classes[0]
	super()
	var tower_sprite: Sprite2D = $Actors/Tower/Sprite2D
	_tower_texture = tower_sprite.texture
	_tower_sprite_position = tower_sprite.position
	_tower_sprite_offset = tower_sprite.offset
	_tower_collision_layer = tower.collision_layer
	var lab_loadout := CardLoadout.new()
	lab_loadout.initial_energy = lab_loadout.energy_limit
	_bind_card_combat($CardHUD, lab_loadout)
	$HUD/Panel/Row/Title.text = "LAB_TITLE"
	spawn_button.hide()
	counters.hide()
	_build_controls()
	_reset()
	_update_readout()


func _start_demo() -> void:
	pass


func _start_studio_validation() -> void:
	pass


func _base_hero_regeneration() -> float:
	return ReferenceStage.hero_hp_per_second


func _tower_attack() -> void:
	pass


func _physics_process(delta: float) -> void:
	super(delta)
	_advance_field_cards(delta)
	if _hero == null:
		return
	if _hero.health.is_alive():
		_hero.regenerate(delta)
	_readout_left -= delta
	if _readout_left <= 0.0:
		_readout_left = 0.1
		_update_readout()
		if _show_geometry:
			queue_redraw()


func _build_controls() -> void:
	var panel := PanelContainer.new()
	panel.theme = preload("res://resources/ui/ashen_theme.tres")
	panel.theme_type_variation = &"ModalPanel"
	$HUD.add_child(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_RIGHT_WIDE)
	panel.offset_left = -398.0
	panel.offset_right = -18.0
	panel.offset_top = 16.0
	panel.offset_bottom = -18.0
	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 12)
	panel.add_child(layout)

	var header := HBoxContainer.new()
	layout.add_child(header)
	var title := Label.new()
	title.theme_type_variation = &"Heading"
	title.add_theme_font_size_override("font_size", 20)
	title.text = tr("LAB_TITLE")
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)
	_button(header, "LAB_EXIT_SHORT", func() -> void: exit_requested.emit(), false)

	var selection := HBoxContainer.new()
	selection.add_theme_constant_override("separation", 8)
	layout.add_child(selection)
	_class_picker = OptionButton.new()
	_class_picker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for definition in classes:
		_class_picker.add_item(tr(HeroConfig.name_key(definition.id)))
	selection.add_child(_class_picker)
	_class_picker.item_selected.connect(_select_class)
	var levels := OptionButton.new()
	for rank in range(1, 6):
		levels.add_item(tr("LAB_LEVEL") % rank)
	selection.add_child(levels)
	levels.item_selected.connect(_select_level)

	var tabs := TabContainer.new()
	tabs.size_flags_vertical = Control.SIZE_EXPAND_FILL
	tabs.add_theme_font_size_override("font_size", 14)
	tabs.add_theme_color_override("font_selected_color", Color("#f5dfad"))
	tabs.add_theme_color_override("font_unselected_color", Color("#bab1a2"))
	tabs.add_theme_stylebox_override("tab_selected", _lab_tab_style(Color("#242729"), Color("#c7a064")))
	tabs.add_theme_stylebox_override("tab_unselected", _lab_tab_style(Color("#181b1e"), Color("#383433")))
	tabs.add_theme_stylebox_override("tab_hovered", _lab_tab_style(Color("#2b2b2b"), Color("#947749")))
	tabs.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	layout.add_child(tabs)
	_build_hero_controls(_lab_page(tabs, "LAB_HERO_ACTIONS"))
	_build_card_controls(_lab_page(tabs, "LAB_CARD_TESTING"))
	_build_target_controls(_lab_page(tabs, "LAB_TARGETS"))
	tabs.tab_changed.connect(_switch_lab_tab)

	layout.add_child(HSeparator.new())
	_message = Label.new()
	_message.add_theme_font_size_override("font_size", 13)
	_message.add_theme_color_override("font_color", Color("#c1b9a9"))
	_message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_message.custom_minimum_size.y = 34
	_message.text = "LAB_DRAG"
	layout.add_child(_message)
	var reset_row := HBoxContainer.new()
	reset_row.add_theme_constant_override("separation", 8)
	layout.add_child(reset_row)
	_button(reset_row, "LAB_CLEAR", _clear_targets)
	_button(reset_row, "LAB_RESET", _reset)


func _lab_tab_style(background: Color, accent: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = background
	style.border_color = accent
	style.border_width_bottom = 2
	style.corner_radius_top_left = 5
	style.corner_radius_top_right = 5
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 8
	style.content_margin_bottom = 8
	return style


func _lab_page(tabs: TabContainer, key: String) -> VBoxContainer:
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	tabs.add_child(scroll)
	tabs.set_tab_title(tabs.get_tab_count() - 1, tr(key))
	var column := VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.add_theme_constant_override("separation", 12)
	scroll.add_child(column)
	return column


func _lab_section(parent: VBoxContainer, key: String) -> VBoxContainer:
	var group := PanelContainer.new()
	group.theme_type_variation = &"ListingPanel"
	parent.add_child(group)
	var controls := VBoxContainer.new()
	controls.add_theme_constant_override("separation", 7)
	group.add_child(controls)
	var heading := Label.new()
	heading.theme_type_variation = &"Heading"
	heading.add_theme_font_size_override("font_size", 15)
	heading.text = tr(key)
	controls.add_child(heading)
	return controls


func _build_hero_controls(page: VBoxContainer) -> void:
	var stats := _lab_section(page, "LAB_ATTRIBUTES")
	_attributes = Label.new()
	_attributes.add_theme_font_size_override("font_size", 14)
	stats.add_child(_attributes)

	var skills := _lab_section(page, "LAB_ACTIONS")
	_mode_picker = OptionButton.new()
	for key in ["LAB_AUTO_BOTH", "LAB_AUTO_BASIC", "LAB_AUTO_PRIMARY", "LAB_MANUAL"]:
		_mode_picker.add_item(tr(key))
	_mode_picker.select(_mode)
	_mode_picker.item_selected.connect(_set_mode)
	skills.add_child(_mode_picker)
	var attacks := HBoxContainer.new()
	skills.add_child(attacks)
	_button(attacks, "LAB_BASIC", _test_action.bind(false))
	_button(attacks, "LAB_PRIMARY", _test_action.bind(true))
	var geometry := CheckButton.new()
	geometry.text = "LAB_GEOMETRY"
	geometry.button_pressed = _show_geometry
	geometry.toggled.connect(func(value: bool) -> void:
		_show_geometry = value
		queue_redraw())
	skills.add_child(geometry)
	_button(skills, "LAB_CARD_COOLDOWNS", _reset_cooldowns)


func _build_card_controls(page: VBoxContainer) -> void:
	var hand := _lab_section(page, "LAB_HAND")
	_card_grade = OptionButton.new()
	_card_grade.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	hand.add_child(_card_grade)
	_card_grade.item_selected.connect(func(_index: int) -> void: _update_card_preview())
	var preview := HBoxContainer.new()
	preview.add_theme_constant_override("separation", 12)
	hand.add_child(preview)
	_card_preview = CardView.new()
	preview.add_child(_card_preview)
	_card_preview.build(true, 0.31, true)
	_card_preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_card_preview.focus_mode = Control.FOCUS_NONE
	_card_preview.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_card_description = Label.new()
	_card_description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_card_description.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_card_description.add_theme_font_size_override("font_size", 14)
	_card_description.add_theme_color_override("font_color", Color("#c6bdac"))
	preview.add_child(_card_description)
	_sync_card_picker()
	var hand_actions := HBoxContainer.new()
	hand_actions.add_theme_constant_override("separation", 8)
	hand.add_child(hand_actions)
	var add := _button(hand_actions, "LAB_CARD_ADD", _add_selected_card)
	add.theme_type_variation = &"PrimaryButton"
	_button(hand_actions, "LAB_CARD_EMPTY_HAND", _clear_hand)

	var energy := _lab_section(page, "HUD_ENERGY")
	var unlimited := CheckButton.new()
	unlimited.text = "LAB_CARD_UNLIMITED"
	unlimited.toggled.connect(func(value: bool) -> void:
		cards.energy_unlimited = value
		_refresh_cards())
	energy.add_child(unlimited)
	_button(energy, "LAB_CARD_REFILL", cards.refill_energy)
	_button(page, "LAB_CARD_CLEAR_EFFECTS", _clear_combat_effects)


func _build_target_controls(page: VBoxContainer) -> void:
	var targets := _lab_section(page, "LAB_ENEMIES")
	_species_picker = OptionButton.new()
	_species_picker.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	for species in Catalog.lightweight_pool:
		var key := "BX_SPECIES_" + String(species.id).to_upper()
		var label := tr(key)
		_species_picker.add_item(label if label != key else String(species.id).capitalize())
	targets.add_child(_species_picker)
	var spawns := HBoxContainer.new()
	targets.add_child(spawns)
	_button(spawns, "LAB_ONE", func() -> void: _spawn(1))
	_button(spawns, "LAB_GROUP", func() -> void: _spawn(group_size))
	_button(targets, "LAB_CARD_BOSS", _spawn_boss)

	var health := _lab_section(page, "LAB_HEALTH")
	var hp_row := HBoxContainer.new()
	health.add_child(hp_row)
	var hp_label := Label.new()
	hp_label.text = "LAB_CARD_SETUP_HP"
	hp_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hp_row.add_child(hp_label)
	_setup_hp = SpinBox.new()
	_setup_hp.min_value = 1.0
	_setup_hp.max_value = 100.0
	_setup_hp.value = 10.0
	_setup_hp.suffix = "%"
	hp_row.add_child(_setup_hp)
	var allies := HBoxContainer.new()
	health.add_child(allies)
	_button(allies, "LAB_CARD_HP_HERO", func() -> void: _set_setup_hp(_hero.health))
	_button(allies, "LAB_CARD_HP_ALLY", _prepare_ally_hp)
	_button(allies, "LAB_CARD_HP_TOWER", func() -> void: _set_setup_hp(_tower_health))
	_button(health, "LAB_CARD_WEAKEN_ENEMIES", _weaken_enemies)
	_button(health, "LAB_WOUND", _add_wounded_ally)
	var tower_damage := CheckButton.new()
	tower_damage.text = "LAB_CARD_TOWER_DAMAGE"
	tower_damage.toggled.connect(func(value: bool) -> void:
		_tower_vulnerable = value
		_tower_health.damage_enabled = value)
	health.add_child(tower_damage)
	_card_readout = Label.new()
	_card_readout.add_theme_font_size_override("font_size", 13)
	_card_readout.add_theme_color_override("font_color", Color("#c6bdac"))
	health.add_child(_card_readout)



func _switch_lab_tab(index: int) -> void:
	_card_testing = index != 0
	card_hud.drop.cancel_drag()
	card_hud.visible = _card_testing
	_tower_health.damage_enabled = _card_testing and _tower_vulnerable
	_refresh_cards()
	_update_readout()
	queue_redraw()


func _cards_allowed() -> bool:
	return _card_testing and super()


func _sync_card_picker() -> void:
	var selection := maxi(_card_grade.selected, 0)
	_card_grade.clear()
	var hero_id := String(classes[_selected_class].id)
	for index in CardRanks.size():
		var card := FieldCatalog.field_definition(hero_id, index + 1)
		_card_grade.add_item("%s · %s" % [CardRanks[index], card.display_title()], index + 1)
	_card_grade.select(selection)
	_update_card_preview()


func _update_card_preview() -> void:
	var card := FieldCatalog.field_definition(String(classes[_selected_class].id), _card_grade.get_selected_id())
	if card != null:
		_card_preview.set_card(card)
		_card_description.text = card.display_description()


func _add_selected_card() -> void:
	if not _cards_allowed():
		return
	var card := FieldCatalog.field_definition(String(protagonist.id), _card_grade.get_selected_id())
	if card != null:
		_message.text = tr("LAB_CARD_ADDED") % card.display_title() if cards.add_choice(card) else tr("LAB_CARD_HAND_FULL")


func _clear_hand() -> void:
	card_hud.drop.cancel_drag()
	cards.hand.clear()
	_refresh_cards()


func _spawn_boss() -> void:
	var species := Bosses.varkhan_species()
	var center := field_card_arena.get_center()
	var top := field_card_arena.position.y + 70.0
	for offset in [0.0, -140.0, 140.0, -280.0, 280.0]:
		if _spawn_at(species, Vector2(center.x + offset, top), 3):
			_message.text = tr("LAB_SPAWNED") % 1
			return
	_message.text = tr("LAB_SPAWNED") % 0


func _set_setup_hp(health: CombatHealth) -> void:
	if health.is_alive():
		health.current = health.maximum * _setup_hp.value * 0.01
		health.changed.emit(health.current, health.maximum)
		_update_readout()


func _prepare_ally_hp() -> void:
	_ensure_support_dummy()
	if is_instance_valid(_support_dummy):
		_set_setup_hp(_support_dummy.health)


func _weaken_enemies() -> void:
	for enemy in enemies.live_targets():
		enemy.limit_health_for_setup(_setup_hp.value * 0.01)


func _reset_cooldowns() -> void:
	for actor in _actors:
		actor.basic_left = 0.0
		actor.skill_left = 0.0
		actor.recovery_left = 0.0
	_update_readout()


func _button(parent: Control, label: String, callback: Callable, expand := true) -> Button:
	var button := Button.new()
	button.text = label
	button.custom_minimum_size.y = 34
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	if expand:
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.pressed.connect(callback)
	parent.add_child(button)
	return button


func _select_class(index: int) -> void:
	_selected_class = index
	_class_picker.select(index)
	_reset()
	_sync_card_picker()


func _select_level(index: int) -> void:
	_rank = index + 1
	_reset()


func _set_mode(index: int) -> void:
	_mode = index as BattleHero.TestMode
	_hero.test_mode = _mode
	if _mode in [BattleHero.TestMode.BASIC, BattleHero.TestMode.PRIMARY]:
		_show_primary = _mode == BattleHero.TestMode.PRIMARY
	_message.text = "LAB_DRAG"


func _test_action(primary: bool) -> void:
	_show_primary = primary
	_set_mode(BattleHero.TestMode.MANUAL)
	_mode_picker.select(_mode)
	_message.text = "LAB_ACTION_OK" if _hero.request_action(primary) else "LAB_ACTION_BLOCKED"
	queue_redraw()


func _spawn(count: int) -> void:
	var species := Catalog.lightweight_pool[_species_picker.selected]
	var added := 0
	var side := -1.0 if _hero.position.x >= BattleBounds.get_center().x else 1.0
	for slot in range(28):
		var column := slot % 4
		var row := slot >> 2
		var row_offset := ceili(row * 0.5) * (1.0 if row % 2 == 1 else -1.0)
		var offset := Vector2(side * (spawn_distance + column * 24.0), row_offset * 26.0)
		if _spawn_at(species, _hero.global_position + offset):
			added += 1
			if added == count:
				break
	_message.text = tr("LAB_SPAWNED") % added


func _spawn_at(species: EnemySpecies, point: Vector2, level := 1) -> bool:
	if not BattleBounds.has_point(point):
		return false
	return enemies.spawn(species, enemies.to_local(point), level, species.catalog_stats) != null


func _add_wounded_ally() -> void:
	_ensure_support_dummy()
	if is_instance_valid(_support_dummy) and _support_dummy.health.is_alive():
		_support_dummy.health.take_damage(_support_dummy.health.current * 0.45)


func _ensure_support_dummy() -> void:
	if is_instance_valid(_support_dummy) and _support_dummy.health.is_alive():
		return
	for offset in [Vector2(38, -12), Vector2(35, 22), Vector2(-36, 20)]:
		var point: Vector2 = _hero.position + offset
		if BattleBounds.has_point(point) and enemies.is_spawn_clear(point):
			_support_dummy = _create_actor(Knight, _rank, point)
			_support_dummy.test_mode = BattleHero.TestMode.MANUAL
			break


func _clear_targets() -> void:
	enemies.clear_enemies()
	_clear_combat_effects()


func _clear_combat_effects() -> void:
	_clear_field_card_effects()
	for actor in _actors:
		actor.clear_actions()
	for shot in _shots:
		if is_instance_valid(shot):
			shot.cancel()
	_shots.clear()
	for child in $Actors.get_children():
		if child is HeroCombatVfx:
			child.queue_free()
	effects.clear()


func _reset() -> void:
	_clear_targets()
	for child in $Actors.get_children():
		if child is BattleHero:
			enemies.unregister_target(child.ally_target)
			child.collision_layer = 0
			child.collision_mask = 0
			child.hide()
			child.queue_free()
	_actors.clear()
	_support_dummy = null
	_dragging_hero = null
	protagonist = classes[_selected_class] if not classes.is_empty() else Knight
	_hero = _create_actor(protagonist, _rank, Vector2(675, 372))
	hero = _hero.visual
	_hero.test_mode = _mode
	_tower_health.damage_enabled = _card_testing and _tower_vulnerable
	_tower_health.current = _tower_health.maximum
	tower.collision_layer = _tower_collision_layer
	_tower_health.changed.emit(_tower_health.current, _tower_health.maximum)
	var tower_sprite: Sprite2D = $Actors/Tower/Sprite2D
	tower_sprite.texture = _tower_texture
	tower_sprite.position = _tower_sprite_position
	tower_sprite.offset = _tower_sprite_offset
	_finished = false
	enemies.running = true
	cards.hand.clear()
	cards.refill_energy()
	_message.text = "LAB_DRAG"
	_update_readout()
	queue_redraw()


func _update_readout() -> void:
	if _attributes == null or _hero == null:
		return
	var stats := _hero.effective_stats()
	_attributes.text = tr("LAB_STATS") % [stats.hp, stats.max_hp, stats.attack, stats.speed,
		stats.detection, stats.regen, stats.basic_reach, _hero.basic_left, stats.basic_interval,
		stats.primary_reach, _hero.skill_left, stats.primary_interval]
	if _card_testing:
		var ally_hp := "—"
		if is_instance_valid(_support_dummy):
			ally_hp = "%.1f/%.1f" % [_support_dummy.health.current, _support_dummy.health.maximum]
		_card_readout.text = tr("LAB_CARD_READOUT") % [ally_hp, _tower_health.current, _tower_health.maximum]


func _draw() -> void:
	super()
	if _card_testing or not _show_geometry or not is_instance_valid(_hero) or not _hero.health.is_alive():
		return
	var stats := _hero.effective_stats()
	var reach: float = stats.primary_reach if _show_primary else stats.basic_reach
	draw_arc(_hero.position, reach, 0.0, TAU, 56, Color("#6fbbdf"), 1.5, true)
	var aim := _hero.position + Vector2.LEFT * reach
	var closest := CombatTarget.closest(enemies.live_targets(), _hero.position, _hero.position,
		_hero.config.detection_radius)
	if closest != null:
		aim = closest.global_position
	var area := _hero.preview_area(_show_primary, aim)
	if area != null and (not area.is_ellipse() or area.radius > 0.0):
		draw_polyline(area.outline(), Color("#eac179"), 1.7, true)


func _end_battle() -> void:
	super()
	_clear_field_card_effects(true)
	_refresh_cards()
