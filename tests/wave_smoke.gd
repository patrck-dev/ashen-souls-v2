extends Node

const Arena := preload("res://scripts/wave_sample.gd")
const Enemy := preload("res://scripts/combat/lightweight_enemy.gd")
const PathA := preload("res://data/stages/knight_path_a.tres")
const PathB := preload("res://data/stages/knight_path_b.tres")

var _failures: int
var _origins: Array[Vector2] = []
var _wins: int
var _species_counts: Dictionary = {}
var _intervals: int
var _capture := false
var _interval_heal: float


func _ready() -> void:
	var arena := get_parent() as Arena
	_capture = "--capture-waves" in OS.get_cmdline_user_args()
	await get_tree().physics_frame
	var director := arena.director
	var simulated_a := _simulate(arena.stage)
	var simulated_b := _simulate(arena.stage)
	_check(simulated_a == simulated_b and simulated_a.size() == 39, "deterministic schedule and population")
	_check(_simulate(PathA).size() == 47 and _simulate(PathB).size() == 52,
		"existing map paths preserve their scheduled populations")
	_check(arena.bars.size() == 3 and arena.segments.get_theme_constant("separation") > 0,
		"three visible progress segments separated by two gaps")
	arena.enemies.enemy_added.connect(_on_admitted)
	director.won.connect(func() -> void: _wins += 1)
	director.phase_changed.connect(func() -> void:
		if director.phase == WaveDirector.Phase.INTERMISSION:
			_intervals += 1
	)
	arena._hero.health.resolved.connect(func(kind: StringName, amount: float, _source: int) -> void:
		if kind == &"heal" and director.phase == WaveDirector.Phase.INTERMISSION:
			_interval_heal += amount
	)
	arena._hero.health.take_damage(4.0)
	var initial_hp := arena._hero.health.current
	for tick in 60:
		await get_tree().physics_frame
	_check(arena._hero.health.current > initial_hp, "hero heals during an active wave")
	var tested_intervals: Array[int] = []
	for tick in 4800:
		await get_tree().physics_frame
		if director.phase == WaveDirector.Phase.INTERMISSION and director.wave_index not in tested_intervals:
			tested_intervals.append(director.wave_index)
			var count := _origins.size()
			var elapsed := director.elapsed
			if arena._hero.health.is_alive():
				arena._hero.health.take_damage(2.0)
			var previous_heal := _interval_heal
			for interval_tick in 45:
				await get_tree().physics_frame
			_check(director.elapsed == elapsed and _origins.size() == count, "no wave progress or spawns in interval")
			if director.wave_index == 0:
				_check(_interval_heal > previous_heal, "hero receives regeneration during first interval")
				if _capture:
					await _save_capture()
		if arena._finished:
			break
	_check(_intervals == 2 and tested_intervals.size() == 2, "three waves and two intermissions")
	_check(director.accepted == 39 and director.skipped == 0, "all configured enemies admitted")
	_check(_species_counts == {"goblin_warrior": 25, "goblin_archer": 9, "skeleton_warrior": 5}, "live first-stage species counts")
	var side_spawns := 0
	var top_spawns := 0
	var field := arena.get_viewport_rect().size
	for origin in _origins:
		var at_top := is_equal_approx(origin.y, 96.0)
		var at_side := is_equal_approx(origin.x, 32.0) or is_equal_approx(origin.x, field.x - 32.0)
		_check(at_top or at_side, "spawn uses only allowed edges")
		_check(origin.y < field.y * 0.85, "no lower origin")
		if at_top:
			top_spawns += 1
		elif at_side:
			side_spawns += 1
	_check(side_spawns > 0 and top_spawns > 0, "top and side sectors exercised")
	_check(_wins == 1 and director.phase == WaveDirector.Phase.COMPLETE and arena.enemies.count() == 0,
		"live combat finishes after final cleanup")
	if arena._hero.health.is_alive():
		arena._hero.health.heal(999.0)
		arena._regenerate_hero(1.0)
		_check(arena._hero.health.current == arena._hero.health.maximum, "regen is capped")
		arena._hero.health.take_damage(999.0)
	arena._regenerate_hero(30.0)
	_check(arena._hero.health.current == 0.0, "regen cannot revive")
	print("WAVE_RESULT accepted=%d skipped=%d wins=%d intervals=%d" % [
		director.accepted, director.skipped, _wins, _intervals])
	if _failures == 0:
		print("GODOT_SMOKE_OK")
	get_tree().quit(0 if _failures == 0 else 1)


func _save_capture() -> void:
	await RenderingServer.frame_post_draw
	var screenshot := get_viewport().get_texture().get_image()
	print("WAVE_VIEWPORT ", screenshot.get_size())
	_check(screenshot.save_png(OS.get_environment("TEMP").path_join("ashen-waves.png")) == OK, "capture saved")


func _simulate(stage: StageDefinition) -> Array[String]:
	var director := WaveDirector.new(stage)
	var entries: Array[String] = []
	var current_tick := PackedInt32Array([0])
	var record := func(sector: WaveEntry.Sector, sequence: int) -> bool:
		entries.append("%d:%d:%d:%s" % [current_tick[0], sector, sequence, director.spawn_species_id])
		return true
	for tick in 6000:
		current_tick[0] = tick
		director.advance(1.0 / 60.0, 0, record)
	return entries


func _on_admitted(enemy: Enemy) -> void:
	_origins.append(enemy.global_position)
	var id := String(enemy.species.id)
	_species_counts[id] = int(_species_counts.get(id, 0))


func _check(condition: bool, label: String) -> void:
	if not condition:
		_failures += 1
		push_error(label)
