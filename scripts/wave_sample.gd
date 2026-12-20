extends "res://scripts/field_card_combat.gd"

const LaneCount := 14
const EntryMargin := 25.0
const Deflection := 38.0

@export var stage: StageDefinition

@onready var wave_hud: VBoxContainer = $HUD/WaveHUD
@onready var phase_label: Label = $HUD/WaveHUD/Phase
@onready var segments: HBoxContainer = $HUD/WaveHUD/Segments

var director: WaveDirector
var bars: Array[ProgressBar] = []
var _lane_cursors := PackedInt32Array([0, 0, 0])
var _last_interval_second := -1
var _round_won := false
var _horde_notice: Label
var _horde_notice_tween: Tween


func _ready() -> void:
	super()
	director = WaveDirector.new(stage)
	director.phase_changed.connect(_sync_phase)
	director.won.connect(_win)
	var background := StyleBoxFlat.new()
	background.bg_color = Color("#343739")
	var fill := StyleBoxFlat.new()
	fill.bg_color = Color("#dbac61")
	for wave in stage.waves:
		var bar := ProgressBar.new()
		bar.custom_minimum_size.y = 8.0
		bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bar.show_percentage = false
		bar.max_value = 1.0
		bar.step = 0.0
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bar.add_theme_stylebox_override("background", background)
		bar.add_theme_stylebox_override("fill", fill)
		segments.add_child(bar)
		bars.append(bar)
	if stage.kill_driven:
		enemies.enemy_defeated.connect(_on_wave_enemy_defeated)
		_horde_notice = Label.new()
		_horde_notice.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_horde_notice.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_horde_notice.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		_horde_notice.add_theme_font_override("font", preload("res://assets/runtime/ui/fonts/NotoSans.ttf"))
		_horde_notice.add_theme_font_size_override("font_size", 24)
		_horde_notice.add_theme_color_override("font_color", Color("#e6c68a"))
		_horde_notice.add_theme_constant_override("outline_size", 0)
		$HUD.add_child(_horde_notice)
		_horde_notice.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
		_horde_notice.offset_left = -300
		_horde_notice.offset_right = 300
		_horde_notice.offset_top = 76
		_horde_notice.offset_bottom = 112
	_sync_phase()


func _on_wave_enemy_defeated(_enemy: Enemy) -> void:
	if _finished:
		return
	director.record_kill()
	bars[director.wave_index].value = director.progress_for(director.wave_index)
	if director.phase == WaveDirector.Phase.ACTIVE:
		_update_kill_label()


func _update_kill_label() -> void:
	phase_label.text = tr("HORDE_KILLS") % [director.wave_index + 1, bars.size(), director.wave_kills, director.wave_target]


func _show_horde_notice(key: String) -> void:
	if _horde_notice_tween != null:
		_horde_notice_tween.kill()
	_horde_notice.text = tr(key)
	_horde_notice.modulate.a = 1.0
	_horde_notice_tween = create_tween()
	_horde_notice_tween.tween_interval(0.8)
	_horde_notice_tween.tween_property(_horde_notice, "modulate:a", 0.0, 0.35)


func _start_demo() -> void:
	pass


func _start_studio_validation() -> void:
	var suite: Node = load("res://tests/wave_smoke.gd").new()
	add_child.call_deferred(suite)


func _base_hero_regeneration() -> float:
	return stage.hero_hp_per_second


func _physics_process(delta: float) -> void:
	super(delta)
	if _finished or _round_won or director == null:
		return
	_regenerate_hero(delta)
	director.advance(delta, enemies.count(), _admit_enemy)
	var index := director.wave_index
	bars[index].value = director.progress_for(index)
	if director.phase == WaveDirector.Phase.INTERMISSION:
		var second := ceili(director.interval_left)
		if second != _last_interval_second:
			_sync_phase()


func _regenerate_hero(delta: float) -> void:
	for actor in _actors:
		actor.regenerate(delta)


func _admit_enemy(sector: WaveEntry.Sector, sequence: int) -> bool:
	var id := director.spawn_species_id
	if id == &"":
		var legacy_ids: Array[StringName] = [&"goblin_warrior", &"goblin_archer", &"skeleton_warrior"]
		id = legacy_ids[sequence % legacy_ids.size()]
	var species: EnemySpecies
	for entry in Catalog.lightweight_pool:
		if entry.id == id:
			species = entry
			break
	if species == null:
		return false
	var size := get_viewport_rect().size
	var start := Vector2.ZERO
	var end := size
	for attempt in 4:
		var lane := _lane_cursors[sector] % LaneCount
		_lane_cursors[sector] += 1
		var fraction := float((lane * 5) % LaneCount) / (LaneCount - 1)
		var route := _route(sector, fraction, Rect2(start, end - start))
		var enemy := enemies.spawn_approaching(species, route[0], route[1],
			director.wave_index + 1, species.catalog_stats, 0)
		if enemy != null:
			return true
	return false


func _route(sector: WaveEntry.Sector, fraction: float, field: Rect2) -> PackedVector2Array:
	var point: Vector2
	var inward: Vector2
	match sector:
		WaveEntry.Sector.TOP:
			point = Vector2(lerpf(field.position.x + EntryMargin, field.end.x - EntryMargin, fraction), field.position.y)
			inward = Vector2.DOWN
		WaveEntry.Sector.LEFT, WaveEntry.Sector.RIGHT:
			var left := sector == WaveEntry.Sector.LEFT
			point = Vector2(field.position.x if left else field.end.x,
				lerpf(field.position.y + 75.0, field.position.y + field.size.y * 0.70, fraction))
			inward = Vector2.RIGHT if left else Vector2.LEFT
	return PackedVector2Array([point - inward * 64.0, point + inward * Deflection])


func _sync_phase() -> void:
	match director.phase:
		WaveDirector.Phase.ACTIVE:
			if stage.kill_driven:
				_update_kill_label()
				_show_horde_notice(["HORDE_START", "HORDE_SECOND", "HORDE_FINAL"][mini(director.wave_index, 2)])
			else:
				phase_label.text = tr("WAVE_ACTIVE") % [director.wave_index + 1, bars.size()]
		WaveDirector.Phase.INTERMISSION:
			if stage.kill_driven and _last_interval_second != ceili(director.interval_left) and is_equal_approx(director.interval_left, stage.intermission_seconds):
				_show_horde_notice("HORDE_CLEARED")
			_last_interval_second = ceili(director.interval_left)
			phase_label.text = tr("WAVE_INTERVAL") % _last_interval_second
		WaveDirector.Phase.CLEANUP:
			phase_label.text = tr("WAVE_CLEANUP")
		WaveDirector.Phase.COMPLETE:
			phase_label.text = tr("COMBAT_VICTORY")


func _win() -> void:
	_round_won = true
	_end_battle()
	_update_hud()


func _tower_died() -> void:
	super()
	phase_label.text = tr("COMBAT_DEFEAT")


func _update_hud() -> void:
	_displayed_hits = enemies.hits_caused
	if _hero == null or _tower_health == null:
		return
	var text := tr("COMBAT_STATUS") % [ceili(_hero.health.current), ceili(_tower_health.current), enemies.deaths]
	if _round_won:
		text += " · " + tr("COMBAT_VICTORY")
	elif _finished:
		text += " · " + tr("COMBAT_DEFEAT")
	if counters.text != text:
		counters.text = text
