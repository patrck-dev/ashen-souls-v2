extends Node

const Arena := preload("res://scripts/wave_sample.gd")
const Enemy := preload("res://scripts/combat/lightweight_enemy.gd")
const PathA := preload("res://data/stages/baseline/knight_path_a.tres")
const PathB := preload("res://data/stages/baseline/knight_path_b.tres")

const BattleScene := preload("res://scenes/vertical_slice_battle.tscn")
const Battle := preload("res://scripts/vertical_slice_battle.gd")
const Matrix := {
	"first_stage": [
		[0, 0.0, "TOP", "goblin_warrior", 5], [0, 6.0, "LEFT", "goblin_warrior", 4],
		[1, 0.0, "RIGHT", "goblin_warrior", 5], [1, 6.0, "TOP", "goblin_archer", 4],
		[1, 6.0, "LEFT", "goblin_warrior", 4], [2, 0.0, "LEFT", "skeleton_warrior", 5],
		[2, 0.0, "RIGHT", "goblin_archer", 5], [2, 7.0, "TOP", "goblin_warrior", 7],
	],
	"knight_path_a": [
		[0, 0.0, "TOP", "skeleton_warrior", 6], [0, 6.0, "LEFT", "goblin_warrior", 5],
		[1, 0.0, "RIGHT", "skeleton_warrior", 6], [1, 6.0, "TOP", "spiked_toad", 5],
		[1, 6.0, "LEFT", "goblin_warrior", 5], [2, 0.0, "LEFT", "skeleton_warrior", 6],
		[2, 0.0, "RIGHT", "goblin_archer", 6], [2, 7.0, "TOP", "spiked_toad", 8],
	],
	"knight_path_b": [
		[0, 0.0, "TOP", "goblin_warrior", 7], [0, 6.0, "LEFT", "werewolf", 5],
		[1, 0.0, "RIGHT", "goblin_assassin", 7], [1, 6.0, "TOP", "goblin_archer", 5],
		[1, 6.0, "LEFT", "werewolf", 5], [2, 0.0, "LEFT", "kobold_archer", 7],
		[2, 0.0, "RIGHT", "goblin_assassin", 7], [2, 7.0, "TOP", "skeleton_warrior", 9],
	],
}
const First := preload("res://data/stages/baseline/first_stage.tres")

var _failures: int
var _origins: Array[Vector2] = []
var _wins: int
var _species_counts: Dictionary = {}
var _intervals: int
var _capture := false
var _interval_heal: float


func _ready() -> void:
	if "--horde-matrix" in OS.get_cmdline_user_args():
		await _validate_matrix()
		return
	var arena := get_parent() as Arena
	_capture = "--capture-waves" in OS.get_cmdline_user_args()
	var director := arena.director
	var simulated_a := _simulate(arena.stage)
	var simulated_b := _simulate(arena.stage)
	_check(simulated_a == simulated_b and simulated_a.size() == 39, "deterministic schedule and population")
	_check(_simulate(PathA).size() == 47 and _simulate(PathB).size() == 52,
		"existing map paths preserve their scheduled populations")
	_check(arena.bars.size() == 3 and arena.segments.get_theme_constant("separation") > 0,
		"three visible progress segments separated by two gaps")
	for enemy in arena.enemies.live_targets():
		_on_admitted(enemy)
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
	await get_tree().physics_frame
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
	_check(_species_counts == {"goblin_warrior": 25, "goblin_archer": 9, "skeleton_warrior": 5}, "live first-stage species counts: %s" % [str(_species_counts)])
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
	_species_counts[id] = int(_species_counts.get(id, 0)) + 1


func _check(condition: bool, label: String) -> void:
	if not condition:
		_failures += 1
		push_error(label)


func _validate_matrix() -> void:
	for stage: StageDefinition in [First, PathA, PathB]:
		var id := String(stage.id)
		var expected: Array = Matrix[id]
		var rows: Array = []
		for wave_index in stage.waves.size():
			for entry in stage.waves[wave_index].entries:
				rows.append([wave_index, entry.at_seconds, WaveEntry.Sector.keys()[entry.sector],
					String(entry.species_id), entry.count])
		_check(rows == expected, id + " resource matches the approved wave matrix")
		_check(_simulate(stage) == _simulate(stage), id + " deterministic director schedule")
		var first := await _play_stage(stage, expected)
		var second := await _play_stage(stage, expected)
		_check(first == second, id + " deterministic admissions and peak across two runs")
	if _failures == 0:
		print("GODOT_SMOKE_OK")
	get_tree().quit(0 if _failures == 0 else 1)


func _play_stage(stage: StageDefinition, rows: Array) -> Dictionary:
	var arena := BattleScene.instantiate() as Battle
	arena.stage = stage
	var state := {"events": [], "peak": 0}
	var outcomes: Array[Dictionary] = []
	add_child(arena)
	var director := arena.director
	var width := arena.get_viewport_rect().size.x
	arena.completed.connect(func(result: Dictionary) -> void: outcomes.append(result))
	arena.enemies.enemy_added.connect(func(enemy: Enemy) -> void:
		var point := enemy.global_position
		var sector := "TOP" if is_equal_approx(point.y, 96.0) else "INVALID"
		if is_equal_approx(point.x, 32.0):
			sector = "LEFT"
		elif is_equal_approx(point.x, width - 32.0):
			sector = "RIGHT"
		state["events"].append([director.wave_index, director.elapsed, sector,
			String(enemy.species.id), point])
		state["peak"] = maxi(state["peak"], arena.enemies.count())
	)
	var choices := 0
	var intervals: Array[int] = []
	director.phase_changed.connect(func() -> void:
		if director.phase == WaveDirector.Phase.INTERMISSION:
			intervals.append(director.wave_index)
			_check(is_equal_approx(director.interval_left, stage.intermission_seconds), "configured interval duration")
	)
	for tick in 7200:
		await get_tree().physics_frame
		if not outcomes.is_empty():
			break
		if arena._selection_holds_combat():
			var before := director.accepted
			var elapsed := director.elapsed
			var offer := arena.current_offers[0]
			await get_tree().physics_frame
			_check(director.accepted == before and director.elapsed == elapsed, "unresolved choice holds wave")
			arena.card_hud.choice_pressed.emit(offer)
			if arena._offered != null:
				arena.card_hud.replacement_pressed.emit(0)
			_check(arena.cards.hand.has(offer) and not arena._awaiting_choice, "chosen card added to hand")
			choices += 1
	var id := String(stage.id)
	var expected_total := 0
	var latest_delay := 0.0
	for row: Array in rows:
		var matched := 0
		for event: Array in state["events"]:
			if event[0] == row[0] and event[2] == row[2] and event[3] == row[3]:
				latest_delay = maxf(latest_delay, float(event[1]) - float(row[1]))
				_check(event[1] >= row[1] and event[1] <= row[1] + 1.0,
					"%s wave %d admission cadence: %s" % [id, row[0] + 1, str(event)])
				matched += 1
		_check(matched == row[4], "%s wave %d species and sector count" % [id, row[0] + 1])
		expected_total += int(row[4])
	_check(director.accepted == expected_total and director.skipped == 0
		and state["events"].size() == expected_total, id + " all scheduled enemies admitted")
	_check(choices == 2 and intervals == [0, 1], id + " two resolved card intervals")
	_check(outcomes.size() == 1, id + " single terminal result")
	var won := not outcomes.is_empty() and bool(outcomes[0]["won"])
	if won:
		_check(director.phase == WaveDirector.Phase.COMPLETE and arena.enemies.count() == 0,
			id + " victory after cleanup")
	elif not outcomes.is_empty():
		_check(not arena._tower_health.is_alive() and not arena.enemies.running, id + " defeat stops combat")
	print("HORDE_RESULT %s accepted=%d skipped=%d peak=%d choices=%d won=%s max_admission_delay=%.3fs" % [
		id, director.accepted, director.skipped, state["peak"], choices, str(won), latest_delay])
	state["won"] = won
	arena.queue_free()
	await get_tree().process_frame
	return state
