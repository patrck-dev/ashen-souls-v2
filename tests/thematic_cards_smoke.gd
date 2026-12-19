extends Node

const Game := preload("res://scripts/vertical_slice.gd")
const Arena := preload("res://scripts/vertical_slice_battle.gd")
const Catalog := preload("res://scripts/cards/collection_catalog.gd")
const Gallery := preload("res://scripts/ui/collection_view.gd")
const Ledger := preload("res://scripts/stages/run_ledger.gd")
const Stage := preload("res://data/stages/first_stage.tres")
const Enemy := preload("res://scripts/combat/lightweight_enemy.gd")

var _failures: int


func _ready() -> void:
	var game := get_parent() as Game
	await get_tree().physics_frame
	var initial_progress: Dictionary = Ledger.totals()["completed"]
	_validate_catalog()
	game._show_collection()
	var gallery := game._content.get_child(0) as Gallery
	await get_tree().process_frame
	_check(gallery._grid.get_child_count() == 70, "gallery shows all seventy slots")
	gallery._discovery_filter.select(1)
	gallery._refresh()
	_check(gallery._grid.get_child_count() == 14, "only fourteen cards known on new profile")
	gallery._discovery_filter.select(2)
	gallery._refresh()
	_check(gallery._grid.get_child_count() == 56, "locked card count")
	var locked := gallery._grid.get_child(0).get_child(1)
	_check(locked is TextureRect and locked.texture == Gallery.Back, "locked card shows only the original back")
	gallery._type_filter.select(1)
	gallery._refresh()
	_check(gallery._grid.get_child_count() == 0, "filters do not reveal locked card metadata")
	gallery._select_class(9)
	gallery._discovery_filter.select(0)
	gallery._type_filter.select(0)
	gallery._refresh()
	_check(gallery._grid.get_child_count() == 5, "class filter keeps five cards")
	if "--capture-thematic-cards" in OS.get_cmdline_user_args():
		await RenderingServer.frame_post_draw
		var shot := get_viewport().get_texture().get_image()
		_check(shot.save_png(OS.get_environment("TEMP").path_join("ashen-thematic-cards.png")) == OK, "capture saved")
	game._select_stage(Stage, "MAP_FIRST")
	game._start()
	var arena := game._battle as Arena
	await get_tree().physics_frame
	_check(arena.cards.hand.size() == 2 and arena.cards.hand[0].id == &"knight_card_1", "real prep opens with themed hand")
	_check(arena._thematic_pool().size() == 4, "class stage temporarily offers affordable cards")
	var recruit := arena._context_card(Arena.Guardian, CompositionCard.Action.RECRUIT)
	arena.cards.hand.assign([recruit])
	arena.cards.energy = 3
	_check(arena._play_card(0, recruit, Vector2(955, 550)), "context card recruits through real battle")
	var guardian := arena.roster[Arena.Guardian.id].actor
	_check(arena._thematic_pool().has(Catalog.definition("guardian", 1))
		and not arena._thematic_pool().has(Catalog.definition("guardian", 2)),
		"recruit immediately contributes only discovered cards")
	guardian.health.take_damage(9999.0)
	_check(not arena._thematic_pool().has(Catalog.definition("guardian", 1)), "fallen hero drops out of future pool")
	var drafted := arena._offers_for_interval()
	_check(drafted.size() == 3 and drafted.any(func(card: BattleCard) -> bool: return card.rank > 0),
		"real draft includes thematic cards alongside composition")
	_validate_plays(arena)
	arena.queue_free()
	await get_tree().process_frame
	_check(Ledger.totals()["completed"] == initial_progress, "temporary cards do not change collection progress")
	_validate_unlock(game)
	if _failures == 0:
		print("GODOT_SMOKE_OK")
	get_tree().quit(0 if _failures == 0 else 1)


func _validate_catalog() -> void:
	var seen := {}
	for hero_id in Catalog.Classes:
		for rank in range(1, 6):
			var card := Catalog.definition(hero_id, rank)
			_check(card != null and card.hero_id == hero_id and rank == card.rank
				and not seen.has(card.id) and card.display_title() != String(card.title_key)
				and not card.display_description().is_empty(), "definition %s %d" % [hero_id, rank])
			seen[card.id] = true
		_check(Catalog.eligible(hero_id, "", {}, 3).size() == 1, "one permanent starter for " + hero_id)
		_check(Catalog.eligible(hero_id, hero_id, {}, 10).size() == 5, "complete temporary arsenal")
		_check(Catalog.eligible(hero_id, hero_id, {}, 3).size() == 4, "cost ceiling applies to draft")
		_check(Catalog.eligible(hero_id, hero_id, {}, 3, true).size() == 5, "free play can bypass ceiling")
	_check(seen.size() == 70 and Catalog.Definitions.cards.size() == 70, "seventy unique IDs")
	_check(Catalog.unlocked_rank("knight", {"knight_path_a": true}) == 2
		and Catalog.unlocked_rank("knight", {"knight_path_b": true}) == 3, "legacy Knight progression preserved")


func _validate_unlock(game: Game) -> void:
	game._run_id = "thematic_cards_smoke_win"
	game._result = {"stage": "knight_path_a", "won": true, "waves": 3, "wave_total": 3, "seconds": 20,
		"kills": {}, "souls": {}, "ashes": 0}
	game._show_results()
	var card_id := Catalog.definition("knight", 2).id
	_check(game._new_cards.has(card_id)
		and Catalog.unlocked_rank("knight", Ledger.totals()["completed"]) == 2,
		"saved first win discovers Knight II and marks it new")
	game._new_cards.erase(card_id)
	game._show_results()
	_check(not game._new_cards.has(card_id), "retry of same win does not mark card new again")
	game._run_id = "thematic_cards_smoke_loss"
	game._result = {"stage": "knight_path_b", "won": false, "waves": 0, "wave_total": 3, "seconds": 5,
		"kills": {}, "souls": {}, "ashes": 0}
	game._show_results()
	_check(Catalog.unlocked_rank("knight", Ledger.totals()["completed"]) == 2, "loss does not discover Knight III")


func _validate_plays(arena: Arena) -> void:
	arena.enemies.clear_enemies()
	var species := Arena.Catalog.lightweight_pool[0]
	var stats := species.catalog_stats.duplicate() as EnemyStats
	stats.max_hp = 100
	var target_point := Vector2(500, 300)
	for card in Catalog.Definitions.cards:
		var point := target_point
		var enemy: Enemy = null
		var health: CombatHealth = null
		match card.target:
			BattleCard.Target.ENEMY_AREA:
				enemy = arena.enemies.spawn(species, target_point, 1, stats)
				_check(enemy != null, "spawn target for " + card.id)
			BattleCard.Target.HERO:
				health = arena._hero.health
				point = arena.hero.global_position + Vector2(0, -24)
			BattleCard.Target.TOWER:
				health = arena._tower_health
				point = arena.tower.position
		if health != null:
			health.heal(999.0)
			health.take_damage(5.0)
		arena.cards.hand.assign([card])
		arena.cards.energy = card.cost
		_check(not arena._play_card(0, card, Vector2(15, 15)) and arena.cards.energy == card.cost,
			"invalid placement preserves " + card.id)
		var old_hp := health.current if health != null else 100.0
		_check(arena._play_card(0, card, point) and arena.cards.hand.is_empty()
			and arena.cards.energy == 0, "valid placement consumes " + card.id)
		if health != null:
			_check(health.current > old_hp, "healing applied " + card.id)
		elif enemy != null:
			_check(enemy.current_hp() < old_hp, "damage applied " + card.id)
			arena.enemies.despawn(enemy)
	var free := Catalog.definition("knight", 5)
	arena._hero.health.take_damage(4.0)
	arena.cards.hand.assign([free])
	arena.cards.energy = 0
	arena.cards.first_card_free = true
	_check(not arena._play_card(0, free, Vector2.ZERO) and arena.cards.first_card_free,
		"invalid target preserves free relic use")
	_check(arena._play_card(0, free, arena.hero.global_position + Vector2(0, -24)) and not arena.cards.first_card_free,
		"valid card consumes free relic use")


func _check(ok: bool, label: String) -> void:
	if not ok:
		_failures += 1
		push_error(label)
