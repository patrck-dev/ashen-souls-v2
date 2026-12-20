extends Node

const BestiaryCatalog := preload("res://data/enemies/species_catalog.tres")
const Group := preload("res://scripts/combat/lightweight_enemy_group.gd")
const Enemy := preload("res://scripts/combat/lightweight_enemy.gd")
const Classes := ["alchemist", "archer", "assassin", "barbarian", "bard", "cleric",
	"druid", "firemage", "guardian", "knight", "lancer", "mage", "necromancer", "paladin"]

var _failures: int


func _ready() -> void:
	if "--capture-windowed" in OS.get_cmdline_user_args():
		get_window().mode = Window.MODE_WINDOWED
		get_window().size = Vector2i(1024, 768)
	var scene := get_parent()
	var group: Group = scene.get_node("Actors/Enemies")
	var effects: DeathEffects = scene.get_node("Actors/DeathEffects")
	var spawn_button: Button = scene.get_node("HUD/Panel/Row/Spawn")
	var defeat_button: Button = scene.get_node("HUD/Panel/Row/Defeat")
	for id in Classes:
		var config := load("res://data/heroes/%s.tres" % id) as HeroConfig
		_check(config != null and config.id == StringName(id) and config.animation != null, id + " configuration")
		if config != null and config.animation != null:
			config.animation.prepare()
		_check(HeroSkill.basic_for_class(id) != null, id + " basic")
		_check(HeroSkill.for_class(id) != null, id + " skill")
	var original_locale := TranslationServer.get_locale()
	TranslationServer.set_locale("pt_BR")
	_check(tr("FOUNDATION_SPAWN") == "Gerar grupo", "pt_BR translation")
	TranslationServer.set_locale("fr")
	_check(tr("FOUNDATION_SPAWN") == "Spawn group", "English fallback")
	TranslationServer.set_locale(original_locale)
	await get_tree().physics_frame
	spawn_button.pressed.emit()
	_check(group.count() == 24, "spawn all 24 and reject immediate overlaps")
	spawn_button.pressed.emit()
	_check(group.count() == 24, "repeated spawn rejects occupied footprints")
	if group.count() == 0:
		get_tree().quit(1)
		return
	var enemy: Enemy = group.live_targets()[0]
	var initial := enemy.position
	var ally := LightweightEnemyTarget.new(initial + Vector2(30, 10), 0, 20, true)
	group.register_target(ally)
	for tick in range(24):
		await get_tree().physics_frame
	_check(enemy.pursuit_target == ally, "staggered targeting")
	_check(initial != enemy.position, "enemy advances")
	_check(enemy.get_collision_mask_value(Enemy.COMMON_ENEMY_LAYER), "mutual collision enabled")
	group.unregister_target(ally)
	for tick in range(480):
		await get_tree().physics_frame
		if group.hits_caused > 0:
			break
	_check(group.hits_caused > 0, "attack hits the tower")
	_check(enemy.pursuit_target == null, "invalid ally released")
	if "--capture-foundation" in OS.get_cmdline_user_args():
		await RenderingServer.frame_post_draw
		var image := get_viewport().get_texture().get_image()
		var output := OS.get_environment("TEMP").path_join("ashen-souls-v2-foundation.png")
		_check(image.save_png(output) == OK, "rendered screenshot")
	defeat_button.pressed.emit()
	defeat_button.pressed.emit()
	_check(group.count() == 0 and group.deaths == 24, "deaths counted once")
	_check(not enemy.is_targetable(), "logical death invalidates immediately")
	_check(effects.active_enemy_fades() == 24, "corpses are presentation only")
	for tick in range(140):
		await get_tree().physics_frame
		if effects.active_enemy_fades() == 0:
			break
	_check(effects.active_enemy_fades() == 0, "fades retire")
	spawn_button.pressed.emit()
	_check(group.count() == 24, "new group after clearing")
	group.clear_enemies()
	await _validate_species(group)
	if _failures == 0:
		print("GODOT_SMOKE_OK")
	get_tree().quit(0 if _failures == 0 else 1)


func _check(condition: bool, label: String) -> void:
	if not condition:
		_failures += 1
		push_error(label)


func _validate_species(group: Group) -> void:
	var ids := {}
	var ranged := 0
	var origin := Vector2(340, 220)
	for species: EnemySpecies in BestiaryCatalog.lightweight_pool:
		var stats := species.catalog_stats
		_check(not ids.has(species.id) and species.bestiary_eligible and species.legacy_sheet != null,
			"catalog identity and eligibility: " + String(species.id))
		ids[species.id] = true
		var is_ranged := stats.attack_type == EnemyStats.AttackType.RANGED
		ranged += int(is_ranged)
		var reach := 64.0 if is_ranged else 32.0
		var enemy := group.spawn(species, origin, 1, stats)
		if enemy == null:
			_check(false, "spawn of " + String(species.id))
			continue
		_check(enemy.current_hp() == stats.max_hp and enemy.attack_reach == reach
			and stats.move_speed > 0.0 and stats.attack_damage > 0.0 and stats.attack_interval > 0.0,
			"effective attributes: " + String(species.id))
		var target := LightweightEnemyTarget.new(origin + Vector2(reach + 4.0, 0.0), 0.0, 100, false)
		group.register_target(target)
		var initial := enemy.global_position
		for tick in 100:
			await get_tree().physics_frame
			if target.hp < 100.0:
				break
		_check(enemy.global_position.x > initial.x and enemy.pursuit_target == target,
			"movement and target acquisition: " + String(species.id))
		_check(is_equal_approx(target.hp, 100.0 - stats.attack_damage),
			"first attack damage: " + String(species.id))
		var ready_at := enemy.next_attack_at
		await get_tree().physics_frame
		_check(enemy.next_attack_at == ready_at and is_equal_approx(target.hp, 100.0 - stats.attack_damage),
			"attack cooldown: " + String(species.id))
		group.unregister_target(target)
		group.despawn(enemy)
		await get_tree().physics_frame
	_check(ids.size() == 30 and ranged == 9, "30 species including nine ranged")
	print("ENEMY_MATRIX species=%d ranged=%d" % [ids.size(), ranged])
