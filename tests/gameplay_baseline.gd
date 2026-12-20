extends SceneTree

const Game := preload("res://scripts/vertical_slice.gd")
const Arena := preload("res://scripts/vertical_slice_battle.gd")
const Map := preload("res://scripts/stages/world_map.gd")
const Enemy := preload("res://scripts/combat/lightweight_enemy.gd")
const Seed := 12501

var _arena: Arena
var _tick := 0
var _actions: Array[Dictionary] = []
var _hold_ticks := 0
var _peak := 0
var _admitted := 0
var _deaths := 0
var _mode: String
var _intervals: Array[Dictionary] = []
var _next_move := 0
var _empty_spans: Array[Dictionary] = []
var _spawns: Array[Dictionary] = []
var _enemy_ticks := 0
var _pressure_ticks := 0
var _tower_damage := 0.0
var _tower_heal := 0.0
var _first_tower_hit := -1


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var profile := OS.get_environment("APPDATA").replace("\\", "/")
	if args.size() < 3 or not profile.get_file().begins_with("ashen-v2-qa-") \
			or not OS.get_user_data_dir().begins_with(profile + "/") \
			or DirAccess.dir_exists_absolute(Arena.Ledger.Directory):
		push_error("Expected stage, behavior and hero in a fresh isolated APPDATA profile")
		quit(1)
		return
	var stages := ["first_stage", "knight_path_a", "knight_path_b"]
	_mode = args[1]
	var hero: HeroConfig
	for definition in Game.HeroChoices:
		if definition.id == StringName(args[2]):
			hero = definition
	if not stages.has(args[0]) or _mode not in ["passive", "active", "tactical"] or hero == null:
		push_error("Unknown stage, behavior or hero")
		quit(1)
		return
	seed(Seed)
	_arena = Game.Battle.instantiate() as Arena
	if _arena.stage != Map.First:
		push_error("The production arena must default to the production First Stage")
		_arena.free()
		quit(1)
		return
	var selected: Array[StageDefinition] = []
	var world := Map.new()
	world.completed = {"first_stage": true, "knight_path_a": true}
	root.add_child(world)
	world.stage_selected.connect(func(stage: StageDefinition, _title: String) -> void: selected.append(stage))
	world._select(stages.find(args[0]))
	world.queue_free()
	if selected.size() != 1 or selected[0].id != StringName(args[0]) or selected[0].resource_path.contains("/baseline/"):
		push_error("World Map did not select the production stage")
		_arena.free()
		quit(1)
		return
	_arena.protagonist = hero
	_arena.stage = selected[0]
	if "--reference" in args:
		_arena.stage = load("res://data/stages/baseline/%s.tres" % args[0]) as StageDefinition
	root.add_child(_arena)
	_arena.enemies.enemy_added.connect(_record_admission)
	_arena._tower_health.resolved.connect(_record_tower_health)
	_arena.enemies.enemy_defeated.connect(func(_enemy: Enemy) -> void: _deaths += 1)
	_arena.director.phase_changed.connect(_record_interval)
	_arena.completed.connect(_completed)
	_actions.append({"type": "initial_hand", "cards": _ids(_arena.cards.hand),
		"hero_hp": _arena._hero.health.maximum})
	for tick in 9000:
		await physics_frame
		_tick = tick + 1
		if _arena._finished:
			break
		if _arena._selection_holds_combat():
			_hold_ticks += 1
			if _hold_ticks >= 31:
				_choose()
		elif _tick % 12 == 0 and not _arena._awaiting_choice:
			if _mode != "passive":
				_play()
			if _mode == "tactical" and _tick >= _next_move:
				_reposition()
		_record_pressure_tick()
	if not _arena._finished:
		push_error("No terminal state before 150 simulated seconds")
		quit(1)


func _record_admission(enemy: Enemy) -> void:
	_admitted += 1
	_peak = maxi(_peak, _arena.enemies.count())
	var point := enemy.global_position
	var width := _arena.get_viewport_rect().size.x
	var sector := "TOP" if is_equal_approx(point.y, 96.0) else "INVALID"
	if is_equal_approx(point.x, 32.0):
		sector = "LEFT"
	elif is_equal_approx(point.x, width - 32.0):
		sector = "RIGHT"
	_spawns.append({"wave": _arena.director.wave_index + 1, "elapsed": _arena.director.elapsed,
		"sector": sector, "species": String(enemy.species.id), "tick": _tick})


func _record_tower_health(kind: StringName, amount: float, _source: int) -> void:
	if kind == &"damage":
		_tower_damage += amount
		if _first_tower_hit == -1:
			_first_tower_hit = _tick
	elif kind == &"heal":
		_tower_heal += amount


func _record_pressure_tick() -> void:
	if _arena._selection_holds_combat():
		return
	var alive := _arena.enemies.count()
	_enemy_ticks += alive
	_pressure_ticks += 1
	if alive != 0:
		return
	var phase: String = WaveDirector.Phase.keys()[_arena.director.phase]
	if not _empty_spans.is_empty():
		var previous := _empty_spans.back() as Dictionary
		if previous["phase"] == phase and previous["last_tick"] == _tick - 1:
			previous["last_tick"] = _tick
			return
	_empty_spans.append({"phase": phase, "first_tick": _tick, "last_tick": _tick})


func _record_interval() -> void:
	if _arena.director.phase == WaveDirector.Phase.INTERMISSION:
		_intervals.append({"wave": _arena.director.wave_index + 1, "start_tick": _tick,
			"countdown": _arena.director.interval_left})
	elif _arena.director.phase == WaveDirector.Phase.ACTIVE and not _intervals.is_empty():
		_intervals.back()["end_tick"] = _tick


func _choose() -> void:
	var offers := _arena.current_offers
	var chosen := offers[0]
	if _mode != "passive":
		for offer in offers:
			if offer is CompositionCard and String(offer.id).begins_with("revive_"):
				chosen = offer
				break
			if offer is CompositionCard and offer.action == CompositionCard.Action.RECRUIT \
					and (chosen is not CompositionCard or offer.hero_class == Arena.Necromancer):
				chosen = offer
	var offered_ids := _ids(offers)
	var replaced := ""
	_arena.card_hud.choice_pressed.emit(chosen)
	if _arena._offered != null:
		var index := 0
		if _mode != "passive":
			for slot in _arena.cards.hand.size():
				if _arena.cards.hand[slot] is not CompositionCard:
					index = slot
					break
		replaced = String(_arena.cards.hand[index].id)
		_arena.card_hud.replacement_pressed.emit(index)
	if _arena._awaiting_choice or not _arena.cards.hand.has(chosen):
		push_error("Choice rejected")
		quit(1)
		return
	_actions.append({"type": "choice", "tick": _tick, "offers": offered_ids,
		"card": String(chosen.id), "replaced": replaced})
	_hold_ticks = 0


func _play() -> void:
	for slot in _arena.cards.hand.size():
		var card := _arena.cards.hand[slot]
		if not _arena.cards.can_pay(slot, card):
			continue
		for point in _targets(card):
			var screen_point := _arena.get_canvas_transform() * point
			if _arena._can_drop_card(slot, card, screen_point) and _arena._play_card(slot, card, screen_point):
				_actions.append({"type": "play", "tick": _tick, "card": String(card.id),
					"cost": card.cost, "x": snappedf(point.x, 0.001), "y": snappedf(point.y, 0.001)})
				return


func _targets(card: BattleCard) -> Array[Vector2]:
	var tower := _arena.tower.global_position
	if card is CompositionCard:
		if card.action == CompositionCard.Action.UPGRADE:
			var slot := _arena.roster.get(card.hero_class.id) as Arena.Slot
			return [slot.actor.global_position + Vector2(0, -24)] if slot != null else []
		return [tower + Vector2(-108, -52), tower + Vector2(108, -52), tower + Vector2(0, -105)]
	if card.target == BattleCard.Target.TOWER:
		return [tower + Vector2(0, -28)] if _arena._tower_health.maximum - _arena._tower_health.current >= card.amount else []
	if card.target == BattleCard.Target.HERO:
		var allies: Array[Vector2] = []
		for slot in _arena.roster.values():
			if slot.alive() and slot.actor.health.maximum - slot.actor.health.current >= card.amount:
				allies.append(slot.actor.global_position + Vector2(0, -24))
		return allies
	var best := Vector2.ZERO
	var best_score := 0.0
	for target in _arena.enemies.live_targets():
		if not target.is_targetable():
			continue
		var score := 0.0
		for enemy in _arena.enemies.live_targets():
			if enemy.is_targetable() and GroundArea.contains(enemy.global_position, target.global_position, card.radius ** 2):
				score += 1.0 + float(enemy.current_hp() <= card.amount)
		if target.global_position.distance_to(tower) <= 120.0:
			score += 0.25
		if score > best_score:
			best_score = score
			best = target.global_position
	return [best] if best_score >= 2.0 else []


func _reposition() -> void:
	var hero := _arena._hero
	if not hero.health.is_alive() or hero._action != null:
		return
	var tower := _arena.tower.global_position
	var nearest: Enemy
	var distance := 170.0
	for enemy in _arena.enemies.live_targets():
		var candidate := enemy.global_position.distance_to(tower)
		if enemy.is_targetable() and candidate < distance:
			nearest = enemy
			distance = candidate
	if nearest == null or hero.global_position.distance_to(nearest.global_position) < 105.0:
		return
	for offset: Vector2 in [Vector2(-52, -12), Vector2(52, -12), Vector2(0, -52)]:
		var point := nearest.global_position + offset
		if _arena._try_reposition(point):
			_actions.append({"type": "reposition", "tick": _tick, "hero": String(hero.config.id),
				"x": snappedf(point.x, 0.001), "y": snappedf(point.y, 0.001)})
			_next_move = _tick + 180
			return


func _ids(cards: Array[BattleCard]) -> Array[String]:
	var ids: Array[String] = []
	for card in cards:
		ids.append(String(card.id))
	return ids


func _completed(result: Dictionary) -> void:
	print("GAMEPLAY_TRACE ", JSON.stringify({"behavior": _mode, "seed": Seed, "result": result,
		"actions": _actions, "intervals": _intervals, "empty_spans": _empty_spans, "ticks": _tick,
		"admission_signals": _admitted, "death_signals": _deaths, "observed_peak": _peak,
		"spawns": _spawns, "enemy_ticks": _enemy_ticks, "pressure_ticks": _pressure_ticks,
		"tower_damage": _tower_damage, "tower_repaired": _tower_heal, "first_tower_hit_tick": _first_tower_hit,
		"stage_resource": _arena.stage.resource_path,
		"wave_durations": [_arena.stage.waves[0].duration, _arena.stage.waves[1].duration, _arena.stage.waves[2].duration],
		"essence_per_energy": _arena.cards.config.essence_per_energy,
		"energy_limit": _arena.cards.config.energy_limit}))
	quit()
