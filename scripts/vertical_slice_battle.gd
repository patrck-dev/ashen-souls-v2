extends "res://scripts/composition_sample.gd"

signal completed(result: Dictionary)

const RelicStore := preload("res://scripts/stages/relic_store.gd")
const CollectionCatalog := preload("res://scripts/cards/collection_catalog.gd")
const Ledger := preload("res://scripts/stages/run_ledger.gd")

const BestiaryStore := preload("res://scripts/stages/bestiary.gd")
const GlobalMasteryStore := preload("res://scripts/stages/global_mastery.gd")
const HeroMasteryStore := preload("res://scripts/stages/hero_mastery.gd")
var _mastery_snapshot: Dictionary = {}
var _collection_snapshot: Dictionary = {}
var _temporary_protagonist := ""

var _run_seconds := 0.0
var _diagnostics := false
var _diagnostic_peak := 0
var _diagnostic_empty_seconds := 0.0
var _diagnostic_active_seconds := 0.0
var _diagnostic_selection_seconds := 0.0
var _diagnostic_initial_energy := 0
var _diagnostic_intermission_seconds := 0.0
var _diagnostic_cleanup_seconds := 0.0
var _diagnostic_empty_combat_seconds := 0.0
var _diagnostic_start_us := 0
var _kills: Dictionary = {}
var _reported := false
const BossDefinitions := preload("res://scripts/stages/boss_catalog.gd")
var _boss: Enemy
var _boss_spawned := false
var _boss_clock := 9.0
var _boss_warning := 0.0
var _boss_recovery := 0.0
var _boss_bar: ProgressBar
var _boss_origin := Vector2.ZERO
var _boss_direction := Vector2.DOWN

func _ready() -> void:
	_mastery_snapshot = HeroMasteryStore.snapshot()["levels"]
	loadout = loadout.duplicate() as CardLoadout
	var global_state := GlobalMasteryStore.snapshot()
	loadout.hand_limit = global_state["hand"]
	loadout.energy_limit = global_state["energy"]
	loadout.essence_per_energy = global_state["essence"]
	global_tower_hp_multiplier = global_state["hp"]
	global_tower_attack_multiplier = global_state["attack"]
	var bestiary_bonuses: Dictionary = BestiaryStore.snapshot()["bonuses"]
	bestiary_hero_attack_bonus = float(bestiary_bonuses["attack"])
	global_tower_hp_multiplier *= 1.0 + float(bestiary_bonuses["tower_hp"])
	global_tower_attack_multiplier *= 1.0 + float(bestiary_bonuses["tower_attack"])
	_collection_snapshot = Ledger.totals()["completed"]
	_temporary_protagonist = String(protagonist.id) if stage.boss_id.is_empty() else ""
	loadout.pool = CollectionCatalog.eligible(String(protagonist.id), _temporary_protagonist,
		_collection_snapshot, loadout.energy_limit)
	loadout.initial_hand = loadout.pool.slice(0, 2)
	super()
	cards.first_card_free = RelicStore.equipped().has(RelicStore.Id)
	_diagnostics = "--gameplay-baseline" in OS.get_cmdline_user_args()
	cards.diagnostics_enabled = _diagnostics
	_diagnostic_initial_energy = cards.energy
	_refresh_cards()
	enemies.enemy_defeated.connect(_record_kill)
	if _diagnostics:
		_diagnostic_start_us = Time.get_ticks_usec()
		enemies.enemy_added.connect(_sample_diagnostic_peak)
	spawn_button.hide()


func _start_studio_validation() -> void:
	# A cena principal coordena seus testes; este combate não inicia a suíte da amostra.
	pass


func _thematic_pool() -> Array[BattleCard]:
	var eligible: Array[BattleCard] = []
	for slot in roster.values():
		if not slot.alive():
			continue
		eligible.append_array(CollectionCatalog.eligible(String(slot.definition.id), _temporary_protagonist,
			_collection_snapshot, cards.config.energy_limit, cards.first_card_free))
	return eligible


func _offers_for_interval() -> Array[BattleCard]:
	var pool := _thematic_pool()
	cards.config.pool = pool
	var previous := super()
	var themes: Array[BattleCard] = []
	for card in pool:
		if not cards.hand.has(card):
			themes.append(card)
	var selected: Array[BattleCard] = []
	var contextual_limit := 3 if themes.is_empty() else 2
	for card in previous:
		if card is CompositionCard and selected.size() < contextual_limit:
			selected.append(card)
	if not themes.is_empty():
		for index in mini(3 - selected.size(), themes.size()):
			selected.append(themes[(director.wave_index + index) % themes.size()])
	for card in previous:
		if selected.size() >= 3:
			break
		if card is CompositionCard and not selected.has(card):
			selected.append(card)
	return selected


func _offer_is_valid(card: BattleCard) -> bool:
	if card is CompositionCard:
		return super(card)
	return _thematic_pool().has(card) and not cards.hand.has(card)


func _mastery_for(definition: HeroConfig) -> Dictionary:
	return _mastery_snapshot.get(String(definition.id), {})

func _physics_process(delta: float) -> void:
	if _diagnostics and not _finished:
		if _selection_holds_combat():
			_diagnostic_selection_seconds += delta
		elif director.phase == WaveDirector.Phase.ACTIVE:
			_diagnostic_active_seconds += delta
			if enemies.count() == 0:
				_diagnostic_empty_seconds += delta
		elif director.phase == WaveDirector.Phase.INTERMISSION:
			_diagnostic_intermission_seconds += delta
		elif director.phase == WaveDirector.Phase.CLEANUP:
			_diagnostic_cleanup_seconds += delta
		if not _selection_holds_combat() and enemies.count() == 0:
			_diagnostic_empty_combat_seconds += delta
	if not _finished and not _selection_holds_combat():
		_run_seconds += delta
	if not _finished and not _selection_holds_combat() and stage.boss_id == &"varkhan":
		if director.phase == WaveDirector.Phase.CLEANUP and not _boss_spawned:
			_spawn_reference_boss()
			if not _boss_spawned and enemies.count() == 0:
				return
		_advance_boss_special(delta)
	super(delta)


func _sample_diagnostic_peak(_enemy: Enemy) -> void:
	_diagnostic_peak = maxi(_diagnostic_peak, enemies.count())

func _spawn_reference_boss() -> void:
	var definition := BossDefinitions.definition("varkhan")
	var stats := EnemyStats.new()
	stats.max_hp = int(definition["hp"])
	stats.attack_damage = float(definition["attack"])
	stats.attack_interval = float(definition["interval"])
	stats.move_speed = float(definition["speed"])
	stats.attack_reach = float(definition["reach"])
	var species := EnemySpecies.new()
	species.id = &"varkhan"
	species.kind = EnemySpecies.Kind.BOSS
	species.runtime = EnemySpecies.Runtime.PROVISIONAL_BOSS
	species.legacy_sheet = preload("res://assets/runtime/bosses/varkhan.png")
	species.visual_scale = 1.5
	for point in [Vector2(640,120), Vector2(420,120), Vector2(860,120)]:
		_boss = enemies.spawn(species, enemies.to_local(point), 3, stats)
		if _boss != null:
			_boss_spawned = true
			_boss_bar = ProgressBar.new()
			_boss_bar.max_value = stats.max_hp
			_boss_bar.value = stats.max_hp
			_boss_bar.custom_minimum_size.y = 14
			wave_hud.add_child(_boss_bar)
			return

func _advance_boss_special(delta: float) -> void:
	if is_instance_valid(_boss) and _boss_bar != null:
		_boss_bar.value = _boss.current_hp()
	elif _boss_bar != null:
		_boss_bar.value = 0
	if not is_instance_valid(_boss) or not _boss.is_targetable():
		if _boss_warning > 0.0:
			_boss_warning = 0.0
			queue_redraw()
		return
	if _boss_warning > 0.0:
		_boss_warning = maxf(0.0, _boss_warning - delta)
		if _boss_warning == 0.0:
			for actor in _actors.duplicate():
				if is_instance_valid(actor) and _inside_boss_cleave(actor.global_position):
					actor.health.take_damage(2.0, -_boss.spawn_id)
			_boss_clock = 9.0
			_boss_recovery = 0.75
			queue_redraw()
		return
	if _boss_recovery > 0.0:
		_boss_recovery = maxf(0.0, _boss_recovery - delta)
		return
	_boss_clock -= delta
	if _boss_clock <= 0.0:
		_boss_origin = _boss.global_position
		_boss_direction = _boss_origin.direction_to(tower.global_position)
		_boss_warning = 1.5
		queue_redraw()

func _inside_boss_cleave(point: Vector2) -> bool:
	var offset := point - _boss_origin
	return offset.dot(_boss_direction) >= 0.0 and offset.dot(_boss_direction) <= 100.0 and absf(offset.dot(_boss_direction.orthogonal())) <= 40.0

func _draw() -> void:
	super()
	if _boss_warning > 0.0 and not _finished:
		var side := _boss_direction.orthogonal() * 40.0
		var end := _boss_origin + _boss_direction * 100.0
		draw_colored_polygon(PackedVector2Array([_boss_origin + side, end + side, end - side, _boss_origin - side]), Color(0.9,0.2,0.1,0.35))

func _record_kill(enemy: Enemy) -> void:
	if not _finished and enemy.species.bestiary_eligible:
		var key := String(enemy.species.id)
		_kills[key] = int(_kills.get(key, 0)) + 1

func _end_battle() -> void:
	super()
	if _reported:
		return
	_reported = true
	var souls := {}
	if _round_won:
		for key in roster:
			souls[String(key)] = 1
	var waves_completed := director.wave_index
	if director.phase == WaveDirector.Phase.INTERMISSION or director.phase == WaveDirector.Phase.CLEANUP or _round_won:
		waves_completed += 1
	var result := {"stage": String(stage.id), "won": _round_won,
		"seconds": int(_run_seconds), "waves": waves_completed,
		"wave_total": stage.waves.size(), "kills": _kills.duplicate(),
		"souls": souls, "ashes": 20 if _round_won else 0}
	if _diagnostics:
		var hero_hp := {}
		for key in roster:
			var slot := roster[key]
			hero_hp[String(key)] = {"hp": slot.actor.health.current, "max_hp": slot.actor.health.maximum, "rank": slot.rank}
		print("GAMEPLAY_BASELINE ", JSON.stringify({
			"stage": String(stage.id), "protagonist": String(protagonist.id),
			"won": _round_won, "combat_seconds": _run_seconds,
			"active_seconds": _diagnostic_active_seconds,
			"selection_hold_seconds": _diagnostic_selection_seconds,
			"intermission_seconds": _diagnostic_intermission_seconds,
			"cleanup_seconds": _diagnostic_cleanup_seconds,
			"empty_combat_seconds": _diagnostic_empty_combat_seconds,
			"wall_seconds": (Time.get_ticks_usec() - _diagnostic_start_us) / 1000000.0,
			"defeat_reason": "" if _round_won else "tower_destroyed",
			"remaining_enemies": enemies.count(), "enemy_deaths": enemies.deaths,
			"empty_active_seconds": _diagnostic_empty_seconds,
			"accepted": director.accepted, "skipped": director.skipped,
			"peak_enemies": _diagnostic_peak, "kills": _kills,
			"tower_hp": _tower_health.current, "tower_max_hp": _tower_health.maximum,
			"heroes": hero_hp, "initial_energy": _diagnostic_initial_energy,
			"energy_generated": cards.diagnostic_energy_generated,
			"energy_spent": cards.diagnostic_energy_spent,
			"essence_wasted_at_cap": cards.diagnostic_essence_wasted,
			"final_energy": cards.energy, "final_essence": cards.essence,
			"cards_played": cards.diagnostic_cards}))
	call_deferred("_emit_completed", result)

func _emit_completed(result: Dictionary) -> void:
	completed.emit(result)
