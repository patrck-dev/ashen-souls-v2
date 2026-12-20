extends Node

const Game := preload("res://scripts/vertical_slice.gd")
const Arena := preload("res://scripts/vertical_slice_battle.gd")
const Ledger := preload("res://scripts/stages/run_ledger.gd")
const Mastery := preload("res://scripts/stages/hero_mastery.gd")
const GlobalMastery := preload("res://scripts/stages/global_mastery.gd")
const Bestiary := preload("res://scripts/stages/bestiary.gd")
const Map := preload("res://scripts/stages/world_map.gd")
const Relics := preload("res://scripts/stages/relic_store.gd")

var _failures := 0


func _ready() -> void:
	var profile := OS.get_environment("APPDATA").replace("\\", "/")
	if not profile.get_file().begins_with("ashen-v2-qa-") or not OS.get_user_data_dir().begins_with(profile + "/"):
		push_error("V2-12.5A requires an isolated APPDATA profile")
		get_tree().quit(1)
		return
	var game := get_parent() as Game
	game._select_stage(Map.First, "MAP_FIRST")
	game._start()
	var arena := game._battle as Arena
	var baseline := arena._hero.effective_stats()
	var baseline_skill := arena._hero._skill_scale(arena._hero._skill)
	var species := Bestiary.Species.lightweight_pool[0]
	var defeated_enemy := arena.enemies.spawn(species, Vector2(320, 220), 1, species.catalog_stats)
	defeated_enemy.take_damage(9999.0)
	arena._tower_health.take_damage(9999.0)
	await get_tree().process_frame
	_check(not game._result["won"] and game._result["waves"] == 0
		and game._result["souls"].is_empty() and Ledger.totals()["ashes"] == 0, "defeat grants no rewards")
	_check(Bestiary.snapshot()["kills"].get(String(species.id), 0) == 1, "defeat persists eligible kills")

	_validate_mastery()
	_validate_bestiary()
	var world := Map.new()
	world.completed = {"knight_path_b": true}
	add_child(world)
	_check(not world._can_enter(Map.Nodes[3]), "Varkhan locked with three energy")
	_check(Ledger.commit_run("qa_energy", {"global_node": "energy"}) == OK, "seed permanent energy")
	world.permanent_max_energy = GlobalMastery.snapshot()["energy"]
	_check(world._can_enter(Map.Nodes[3]) and not world._can_enter(Map.Nodes[4]), "only Varkhan opens")
	world.stage_selected.connect(game._select_stage)
	world._select(3)
	world.queue_free()
	game._start()
	arena = game._battle as Arena
	_check(arena.cards.config.energy_limit == 4, "Varkhan battle loads permanent energy")
	var effective := arena._hero.effective_stats()
	_check(is_equal_approx(effective["max_hp"], baseline["max_hp"] * 1.2), "mastery health")
	_check(is_equal_approx(effective["attack"], baseline["attack"] * 1.1 * 1.03), "mastery and bestiary attack")
	_check(is_equal_approx(effective["basic_interval"], baseline["basic_interval"] / 1.1), "mastery basic speed")
	_check(is_equal_approx(effective["basic_reach"], baseline["basic_reach"] * 1.05), "mastery basic reach")
	_check(is_equal_approx(effective["primary_interval"], baseline["primary_interval"] * 0.9), "mastery skill recovery")
	_check(is_equal_approx(arena._hero._skill_scale(arena._hero._skill), baseline_skill * 1.15), "mastery skill power")
	_check(is_equal_approx(arena._tower_health.maximum, 102.0)
		and is_equal_approx(arena.global_tower_attack_multiplier, 1.02), "bestiary tower health and damage")

	var intervals := 0
	for tick in 6000:
		await get_tree().physics_frame
		if arena._awaiting_choice and arena._offered == null:
			intervals += 1
			arena._choose(arena.current_offers[0])
			if arena._offered != null:
				arena._replace(0)
		for enemy in arena.enemies.live_targets().duplicate():
			if enemy != arena._boss:
				enemy.take_damage(9999.0)
				_check(enemy.take_damage(9999.0) == 0.0, "dead enemy cannot be hit twice")
		if arena._boss_spawned or arena._finished:
			break
	if not arena._boss_spawned or not is_instance_valid(arena._boss):
		_check(false, "Varkhan reaches the arena")
		_finish()
		return
	_check(intervals == 2 and arena.director.accepted == 52 and arena.director.skipped == 0,
		"Varkhan stage admits 52 enemies through two card intervals")
	_check(not arena._finished and arena.director.phase == WaveDirector.Phase.CLEANUP
		and arena._boss.current_hp() == 150.0 and arena._boss.attack_reach == 48.0, "Varkhan gates victory")
	for tick in 180:
		await get_tree().physics_frame
	arena._advance_boss_special(9.0)
	arena._hero.global_position = arena._boss_origin + arena._boss_direction * 30.0
	arena.set_physics_process(false)
	var hp := arena._hero.health.current
	_check(arena._boss_warning > 0.0, "Varkhan telegraphs cleave")
	if "--capture-foundation-progression" in OS.get_cmdline_user_args():
		await RenderingServer.frame_post_draw
		var image := get_viewport().get_texture().get_image()
		_check(image.save_png(OS.get_environment("V2_QA_CAPTURE")) == OK, "Varkhan screenshot")
	arena._advance_boss_special(1.5)
	_check(is_equal_approx(arena._hero.health.current, hp - 2.0), "Varkhan cleave resolves damage")
	arena._boss.take_damage(9999.0)
	arena.set_physics_process(true)
	for tick in 240:
		if game._battle == null:
			break
		await get_tree().physics_frame
	var result := game._result
	var reported_kills := 0
	for count: int in result["kills"].values():
		reported_kills += count
	_check(result["won"] and result["stage"] == "boss_varkhan" and result["waves"] == 3
		and reported_kills == 52 and result["kills"] == {
			"goblin_warrior": 7, "werewolf": 10, "goblin_assassin": 14,
			"goblin_archer": 5, "kobold_archer": 7, "skeleton_warrior": 9
		}, "single eligible kill per enemy")
	_check(Ledger.totals()["victories"] == 1 and Ledger.totals()["ashes"] == 20
		and Mastery.snapshot()["balances"]["knight"] == 1 and game._new_relic and Relics.unlocked(),
		"victory persists one reward and unlocks Ember Crown")
	_check(Ledger.commit_run(game._run_id, result) == OK and Ledger.totals()["victories"] == 1
		and Bestiary.snapshot()["kills"]["goblin_warrior"] == 858, "replayed result is idempotent")
	_finish()


func _validate_mastery() -> void:
	_check(Mastery.purchase("knight", "attack") == ERR_UNAVAILABLE, "insufficient funds")
	_check(Ledger.commit_run("qa_souls", {"souls": {"knight": 1200}}) == OK, "fund isolated mastery")
	_check(Mastery.purchase("knight", "skill_recovery") == ERR_UNAVAILABLE
		and Mastery.purchase("knight", "skill_power") == ERR_UNAVAILABLE, "skill progression gate")
	var balance := 1200
	for category: String in ["attack", "vitality", "attack_speed", "attack_range", "skill_recovery", "skill_power"]:
		var level := 0
		for cost: int in [10, 20, 35, 55, 80]:
			level += 1
			balance -= cost
			_check(Mastery.purchase("knight", category) == OK, "purchase %s %d" % [category, level])
			var state := Mastery.snapshot()
			_check(state["levels"].get("knight", {}).get(category, 0) == level
				and state["balances"]["knight"] == balance, "disk reread and cost %s %d" % [category, level])
		_check(Mastery.purchase("knight", category) == ERR_UNAVAILABLE, "level cap " + category)


func _validate_bestiary() -> void:
	for boundary: Vector2i in [Vector2i(100, 1), Vector2i(350, 2), Vector2i(850, 3)]:
		_check(Bestiary.rank(boundary.x - 1) == boundary.y - 1
			and Bestiary.rank(boundary.x) == boundary.y, "cumulative boundary %d" % boundary.x)
	_check(Ledger.commit_run("qa_bestiary", {"kills": {
		"goblin_warrior": 850, "goblin_archer": 850, "skeleton_warrior": 850, "goblin_assassin": 850
	}}) == OK, "fund isolated bestiary")
	var bonuses: Dictionary = Bestiary.snapshot()["bonuses"]
	_check(is_equal_approx(bonuses["attack"], 0.03) and is_equal_approx(bonuses["tower_attack"], 0.02)
		and is_equal_approx(bonuses["tower_hp"], 0.02), "original and half-rate bestiary bonuses")


func _finish() -> void:
	if _failures == 0:
		print("V2_12_5A_OK mastery=30 varkhan=52 intervals=2")
		print("GODOT_SMOKE_OK")
	get_tree().quit(0 if _failures == 0 else 1)


func _check(condition: bool, label: String) -> void:
	if not condition:
		_failures += 1
		push_error(label)
