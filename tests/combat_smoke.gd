extends Node

const Arena := preload("res://scripts/combat_sample.gd")
const Enemy := preload("res://scripts/combat/lightweight_enemy.gd")
var _failures: int


func _ready() -> void:
	var arena := get_parent() as Arena
	await get_tree().physics_frame
	var group := arena.enemies
	group.running = false
	arena._tower_cooldown = 99.0
	var species := Arena.Catalog.lightweight_pool[0]
	var durable := species.catalog_stats.duplicate() as EnemyStats
	durable.max_hp = 50
	var origin := arena._hero.position
	var bars := arena._hero.bars
	_check(bars.is_visible_in_tree() and bars.health_fraction == 1.0 and bars.skill_fraction == 1.0,
		"hero begins with full health and a ready skill")
	arena._hero.health.take_damage(8.0)
	var injured_fraction := bars.health_fraction
	_check(is_equal_approx(injured_fraction, 17.0 / 25.0), "health bar reflects damage")
	arena._hero.health.heal(2.0)
	_check(is_equal_approx(bars.health_fraction, 19.0 / 25.0), "health bar reflects healing")
	var first: Enemy = group.spawn(species, origin + Vector2(35, -13), 1, durable)
	var second: Enemy = group.spawn(species, origin + Vector2(35, 13), 1, durable)
	var outside: Enemy = group.spawn(species, origin + Vector2(-20, -70), 1, durable)
	if first == null or second == null or outside == null:
		push_error("Combat fixture could not spawn")
		get_tree().quit(1)
		return
	arena._hero.skill_left = 2.0
	for tick in range(45):
		await get_tree().physics_frame
		if arena._hero.basic_hits > 0:
			break
	var damage := arena._hero.power * arena._hero._basic.damage
	_check(arena._hero.basic_hits == 2, "basic hits two targets")
	_check(is_equal_approx(first.current_hp(), durable.max_hp - damage), "first target receives one hit")
	_check(is_equal_approx(second.current_hp(), durable.max_hp - damage), "second target receives one hit")
	_check(is_equal_approx(outside.current_hp(), durable.max_hp), "outside target is untouched")
	arena._hero.skill_left = 0.0
	for tick in range(45):
		await get_tree().physics_frame
		if arena._hero.skill_hits > 0:
			break
	_check(arena._hero.skill_hits == 2 and arena._hero.basic_hits == 2, "skill executes during basic cooldown")
	_check(bars.skill_fraction > 0.0 and bars.skill_fraction < 0.2, "skill bar resets and begins recharging")
	var charge := bars.skill_fraction
	if "--capture-combat" in OS.get_cmdline_user_args():
		await RenderingServer.frame_post_draw
		var screenshot := get_viewport().get_texture().get_image()
		print("COMBAT_VIEWPORT ", screenshot.get_size())
		_check(screenshot.save_png(OS.get_environment("TEMP").path_join("ashen-combat.png")) == OK,
			"combat capture saved")
	_check(not arena._try_reposition(arena.tower.position), "drop on tower rejected")
	var new_point := origin + Vector2(70, 65)
	var facing := arena.hero.flip_h
	_check(arena._try_reposition(new_point), "valid drop")
	_check(arena._hero.position == new_point and arena._hero.ally_target.position == new_point, "drop synchronizes targeting")
	_check(bars.global_position.x == new_point.x, "bars follow the repositioned hero")
	_check(is_equal_approx(arena._hero.recovery_left, 0.5) and arena.hero.flip_h == facing, "drop preserves facing and starts recovery")
	for tick in range(16):
		await get_tree().physics_frame
	_check(arena._hero.position == new_point and arena._hero.recovery_left > 0.0, "recovery pauses movement")
	_check(bars.skill_fraction > charge, "skill charge continues during reposition recovery")
	arena._hero.health.take_damage(999.0)
	_check(not arena._hero.ally_target.active and not arena.hero.is_visible_in_tree(), "hero death disables targeting and play")
	_check(not bars.is_visible_in_tree(), "hero death hides combat bars")
	arena._tower_health.take_damage(999.0)
	_check(arena._finished and not group.running, "tower defeat stops the group")
	if _failures == 0:
		print("GODOT_SMOKE_OK")
	get_tree().quit(0 if _failures == 0 else 1)


func _check(condition: bool, label: String) -> void:
	if not condition:
		_failures += 1
		push_error(label)
