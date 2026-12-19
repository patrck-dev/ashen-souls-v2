extends "res://scripts/combat_sample.gd"

signal exit_requested

const ReferenceStage: StageDefinition = preload("res://data/stages/first_stage.tres")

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


func _ready() -> void:
	if not classes.is_empty():
		protagonist = classes[0]
	super()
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
	$HUD.add_child(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	panel.offset_left = -327.0
	panel.offset_right = -32.0
	panel.offset_top = 78.0
	panel.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	var pad := MarginContainer.new()
	for side in ["left", "top", "right", "bottom"]:
		pad.add_theme_constant_override("margin_" + side, 12)
	panel.add_child(pad)
	var column := VBoxContainer.new()
	pad.add_child(column)
	_class_picker = OptionButton.new()
	for definition in classes:
		_class_picker.add_item(tr(HeroConfig.name_key(definition.id)))
	column.add_child(_class_picker)
	_class_picker.item_selected.connect(_select_class)
	var levels := OptionButton.new()
	for rank in range(1, 6):
		levels.add_item(tr("LAB_LEVEL") % rank)
	column.add_child(levels)
	levels.item_selected.connect(_select_level)
	_attributes = Label.new()
	column.add_child(_attributes)
	column.add_child(HSeparator.new())
	_species_picker = OptionButton.new()
	for species in Catalog.lightweight_pool:
		var key := "BX_SPECIES_" + String(species.id).to_upper()
		var label := tr(key)
		_species_picker.add_item(label if label != key else String(species.id).capitalize())
	column.add_child(_species_picker)
	var spawns := HBoxContainer.new()
	column.add_child(spawns)
	_button(spawns, "LAB_ONE", func() -> void: _spawn(1))
	_button(spawns, "LAB_GROUP", func() -> void: _spawn(group_size))
	_mode_picker = OptionButton.new()
	for key in ["LAB_AUTO_BOTH", "LAB_AUTO_BASIC", "LAB_AUTO_PRIMARY", "LAB_MANUAL"]:
		_mode_picker.add_item(tr(key))
	_mode_picker.select(_mode)
	_mode_picker.item_selected.connect(_set_mode)
	column.add_child(_mode_picker)
	var attacks := HBoxContainer.new()
	column.add_child(attacks)
	_button(attacks, "LAB_BASIC", _test_action.bind(false))
	_button(attacks, "LAB_PRIMARY", _test_action.bind(true))
	var geometry := CheckButton.new()
	geometry.text = "LAB_GEOMETRY"
	geometry.button_pressed = _show_geometry
	geometry.toggled.connect(func(value: bool) -> void:
		_show_geometry = value
		queue_redraw())
	column.add_child(geometry)
	_button(column, "LAB_WOUND", _add_wounded_ally)
	var reset_row := HBoxContainer.new()
	column.add_child(reset_row)
	_button(reset_row, "LAB_CLEAR", _clear_targets)
	_button(reset_row, "LAB_RESET", _reset)
	_button(column, "LAB_EXIT", func() -> void: exit_requested.emit())
	_message = Label.new()
	_message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_message.custom_minimum_size = Vector2(250, 42)
	_message.text = "LAB_DRAG"
	column.add_child(_message)


func _button(parent: Control, label: String, callback: Callable) -> void:
	var button := Button.new()
	button.text = label
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.pressed.connect(callback)
	parent.add_child(button)


func _select_class(index: int) -> void:
	_selected_class = index
	_class_picker.select(index)
	_reset()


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


func _spawn_at(species: EnemySpecies, point: Vector2) -> bool:
	if not BattleBounds.has_point(point):
		return false
	return enemies.spawn(species, enemies.to_local(point), 1, species.catalog_stats) != null


func _add_wounded_ally() -> void:
	if not is_instance_valid(_support_dummy):
		for offset in [Vector2(38, -12), Vector2(35, 22), Vector2(-36, 20)]:
			var point: Vector2 = _hero.position + offset
			if BattleBounds.has_point(point) and enemies.is_spawn_clear(point):
				_support_dummy = _create_actor(Knight, _rank, point)
				_support_dummy.test_mode = BattleHero.TestMode.MANUAL
				break
	if is_instance_valid(_support_dummy) and _support_dummy.health.is_alive():
		_support_dummy.health.take_damage(_support_dummy.health.current * 0.45)


func _clear_targets() -> void:
	enemies.clear_enemies()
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
	_tower_health.damage_enabled = false
	_finished = false
	enemies.running = true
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


func _draw() -> void:
	super()
	if not _show_geometry or not is_instance_valid(_hero) or not _hero.health.is_alive():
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
