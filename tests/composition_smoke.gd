extends Node

const Arena := preload("res://scripts/composition_sample.gd")
const Action := CompositionCard.Action
var _failures: int


func _ready() -> void:
	var arena := get_parent() as Arena
	await get_tree().physics_frame
	_check(arena.roster.size() == 1 and arena.roster.has(Arena.Knight.id), "only the protagonist begins recruited")
	var guardian_card := arena._context_card(Arena.Guardian, Action.RECRUIT)
	var necromancer_card := arena._context_card(Arena.Necromancer, Action.RECRUIT)
	var lancer_card := arena._context_card(Arena.Lancer, Action.RECRUIT)
	var reserved := Vector2(920, 545)
	var necro_point := Vector2(1040, 440)
	var upgrade := arena._context_card(Arena.Guardian, Action.UPGRADE)
	var revive := arena._context_card(Arena.Guardian, Action.REVIVE)
	var capture := "--capture-card-presentation" in OS.get_cmdline_user_args()
	_check(not arena._offer_is_valid(upgrade) and not arena._offer_is_valid(revive), "absent class only has recruit")
	for tick in 1100:
		if arena._awaiting_choice:
			break
		await get_tree().physics_frame
	_check(arena._awaiting_choice and arena.current_offers.size() == 3, "first interval offers three contextual choices")
	if capture:
		for frame in range(12):
			await get_tree().process_frame
		await _capture("ashen-card-backs.png")
	var offered_guardian: BattleCard = null
	for index in arena.current_offers.size():
		if arena.current_offers[index].id == guardian_card.id:
			offered_guardian = arena.current_offers[index]
			var view := arena.card_hud.choice_row.get_child(index) as BaseButton
			for tick in range(90):
				if not view.disabled:
					break
				await get_tree().process_frame
			if capture:
				for frame in range(14):
					await get_tree().process_frame
				await _capture("ashen-card-faces.png")
			view.pressed.emit()
			if capture:
				for frame in range(30):
					await get_tree().process_frame
				await _capture("ashen-card-selection.png")
			for tick in range(100):
				if not arena._awaiting_choice:
					break
				await get_tree().process_frame
			break
	if offered_guardian == null or not arena.cards.hand.has(offered_guardian):
		push_error("Guardian offer did not reach the hand")
		get_tree().quit(1)
		return
	var recruited := arena._play_card(arena.cards.hand.find(offered_guardian), offered_guardian, reserved)
	_check(recruited, "guardian recruited from the real interval offer")
	if not recruited:
		get_tree().quit(1)
		return
	var slot := arena.roster[Arena.Guardian.id]
	_check(slot.rank == 1 and slot.actor.health.is_alive() and slot.actor.ally_target.active, "recruited hero enters combat")
	_check(not _play(arena, guardian_card, reserved + Vector2(70, 0)), "duplicate class rejected")
	var origin := slot.actor.position
	_check(_play(arena, upgrade, origin + Vector2(0, -24)), "upgrade uses matching hero target")
	_check(slot.rank == 2 and slot.actor.level == 2, "temporary level two applied")
	var previous := slot.actor
	previous.health.take_damage(9999.0)
	_check(arena.roster.size() == 2 and not slot.alive() and not previous.ally_target.active,
		"death reserves slot and invalidates target")
	_check(not arena._offer_is_valid(guardian_card) and not arena._offer_is_valid(upgrade)
		and arena._offer_is_valid(revive), "fallen class only offers revival")
	await get_tree().physics_frame
	_check(_play(arena, revive, reserved + Vector2(60, 25)), "revive uses a clear drop")
	_check(slot.alive() and slot.actor != previous and slot.rank == 2 and slot.actor.level == 2
		and slot.actor.health.current <= slot.actor.health.maximum * 0.51, "revive preserves level and returns half HP")
	_check(_play(arena, necromancer_card, necro_point), "third distinct hero recruited")
	_check(not _play(arena, lancer_card, Vector2(1060, 520)) and arena.roster.size() == 3,
		"fourth class rejected at three slots")
	var actor := slot.actor
	var previous_damage := actor.power
	for level in range(3, 6):
		_check(_play(arena, upgrade, actor.position + Vector2(0, -24)), "upgrade through level %d" % level)
	_check(actor.level == 5 and actor.power > previous_damage, "level five affects resolved damage")
	_check(not _play(arena, upgrade, actor.position + Vector2(0, -24)), "level six rejected")
	var necromancer := arena.roster[Arena.Necromancer.id].actor
	necromancer.test_mode = BattleHero.TestMode.MANUAL
	var spell := HeroSkill.for_class(Arena.Necromancer.id)
	var prior := arena._actors.size()
	arena._summon(actor, spell)
	_check(arena._actors.size() == prior, "guardian cannot summon")
	arena._summon(necromancer, spell)
	_check(arena._actors.size() == 5 and arena.roster.size() == 3, "two skeletons use no composition slot")
	arena._summon(necromancer, spell)
	_check(arena._actors.size() == 5, "skeleton count capped")
	for unit in arena._actors:
		if unit.config == Arena.Skeleton:
			unit.lifetime = 0.01
	await get_tree().physics_frame
	await get_tree().physics_frame
	_check(arena._actors.size() == 3 and arena.roster.size() == 3, "temporary skeletons leave combat")
	_check(arena._offers_for_interval().all(func(card: BattleCard) -> bool:
		return card is not CompositionCard or card.action != Action.RECRUIT),
		"full roster receives no recruit offers")
	var species := Arena.Catalog.lightweight_pool[0]
	var durable := species.catalog_stats.duplicate() as EnemyStats
	durable.max_hp = 40
	var opponent := arena.enemies.spawn(species, actor.position + Vector2(-33, 0), 1, durable)
	if opponent != null:
		for tick in 75:
			if actor.basic_hits + actor.skill_hits > 0:
				break
			await get_tree().physics_frame
	_check(opponent != null and actor.basic_hits + actor.skill_hits > 0,
		"recruited guardian independently acquires and attacks")
	if "--capture-composition" in OS.get_cmdline_user_args():
		await RenderingServer.frame_post_draw
		var shot := get_viewport().get_texture().get_image()
		_check(shot.save_png(OS.get_environment("TEMP").path_join("ashen-composition.png")) == OK,
			"capture saved")
	if _failures == 0:
		print("GODOT_SMOKE_OK")
	get_tree().quit(0 if _failures == 0 else 1)


func _play(arena: Arena, card: BattleCard, point: Vector2) -> bool:
	arena.cards.hand.assign([card])
	arena.cards.energy = arena.cards.config.energy_limit
	var spent := arena.cards.energy
	var success := arena._play_card(0, card, point)
	_check(arena.cards.energy == spent - (card.cost if success else 0),
		"contextual placement consumes energy only on success")
	_check(arena.cards.hand.size() == (0 if success else 1),
		"contextual placement removes the card only on success")
	return success


func _check(condition: bool, label: String) -> void:
	if not condition:
		_failures += 1
		push_error(label)


func _capture(filename: String) -> void:
	await RenderingServer.frame_post_draw
	var shot := get_viewport().get_texture().get_image()
	_check(shot.save_png(OS.get_environment("TEMP").path_join(filename)) == OK, "captured " + filename)
