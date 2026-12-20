extends "res://scripts/card_sample.gd"

const MaximumHeroes := 3
const MaximumLevel := 5
const Guardian: HeroConfig = preload("res://data/heroes/guardian.tres")
const Lancer: HeroConfig = preload("res://data/heroes/lancer.tres")
const Necromancer: HeroConfig = preload("res://data/heroes/necromancer.tres")
const Candidates: Array[HeroConfig] = [Guardian, Necromancer, Lancer]

@onready var roster_label: Label = $CardHUD/Roster/Labels


class Slot:
	var definition: HeroConfig
	var rank := 1
	var actor: BattleHero

	func _init(hero: HeroConfig, unit: BattleHero) -> void:
		definition = hero
		actor = unit

	func alive() -> bool:
		return actor.health.is_alive()


var roster: Dictionary[StringName, Slot] = {}


func _ready() -> void:
	super()
	roster[protagonist.id] = Slot.new(protagonist, _hero)
	_update_hud()


func _start_studio_validation() -> void:
	var suite: Node = load("res://tests/composition_smoke.gd").new()
	add_child.call_deferred(suite)


func _hero_limit() -> int:
	return stage.hero_limit if stage.hero_limit > 0 else MaximumHeroes


func _recruit_candidates() -> Array[HeroConfig]:
	return stage.recruit_candidates if stage.hero_limit > 0 else Candidates


func _offers_for_interval() -> Array[BattleCard]:
	var offers: Array[BattleCard] = []
	for slot in roster.values():
		if not slot.alive():
			_append_offer(offers, slot.definition, CompositionCard.Action.REVIVE)
	# Reserva a opção de evoluir um herói vivo mesmo quando há candidatos a recruta.
	var evolution: Slot
	for slot in roster.values():
		if slot.alive() and slot.rank < MaximumLevel:
			evolution = slot
			break
	var recruit_limit := 3 if evolution == null else 2
	var candidates := _recruit_candidates()
	for index in candidates.size():
		if offers.size() >= recruit_limit:
			break
		var candidate := candidates[(director.wave_index + index) % candidates.size()]
		if roster.size() < _hero_limit() and not roster.has(candidate.id):
			_append_offer(offers, candidate, CompositionCard.Action.RECRUIT)
	if evolution != null:
		_append_offer(offers, evolution.definition, CompositionCard.Action.UPGRADE)
	for slot in roster.values():
		if slot != evolution and slot.alive() and slot.rank < MaximumLevel:
			_append_offer(offers, slot.definition, CompositionCard.Action.UPGRADE)
	for card in super():
		if offers.size() < 3:
			offers.append(card)
	return offers


func _append_offer(offers: Array[BattleCard], definition: HeroConfig, action: CompositionCard.Action) -> void:
	if offers.size() >= 3:
		return
	var card := _context_card(definition, action)
	if card.cost <= loadout.energy_limit:
		offers.append(card)


func _context_card(definition: HeroConfig, action: CompositionCard.Action) -> CompositionCard:
	var card := CompositionCard.new()
	card.hero_class = definition
	card.action = action
	match action:
		CompositionCard.Action.RECRUIT:
			card.id = StringName("recruit_" + definition.id)
			card.title_key = &"COMPOSE_RECRUIT"
			card.description_key = &"COMPOSE_RECRUIT_HELP"
		CompositionCard.Action.UPGRADE:
			card.id = StringName("upgrade_" + definition.id)
			card.title_key = &"COMPOSE_UPGRADE"
			card.description_key = &"COMPOSE_UPGRADE_HELP"
		CompositionCard.Action.REVIVE:
			card.id = StringName("revive_" + definition.id)
			card.title_key = &"COMPOSE_REVIVE"
			card.description_key = &"COMPOSE_REVIVE_HELP"
			card.cost = 2
	return card


func _offer_is_valid(card: BattleCard) -> bool:
	if card is not CompositionCard:
		return super(card)
	var slot: Slot = roster.get(card.hero_class.id)
	match card.action:
		CompositionCard.Action.RECRUIT:
			return _recruit_candidates().has(card.hero_class) and slot == null and roster.size() < _hero_limit()
		CompositionCard.Action.UPGRADE:
			return slot != null and slot.alive() and slot.rank < MaximumLevel
		CompositionCard.Action.REVIVE:
			return slot != null and not slot.alive()
	return false


func _automatic_upgrade_target(card: BattleCard) -> Variant:
	if card is not CompositionCard or card.action != CompositionCard.Action.UPGRADE or not _offer_is_valid(card):
		return null
	var slot: Slot = roster.get(card.hero_class.id)
	return get_canvas_transform() * slot.actor.global_position


func _field_roster() -> Array[BattleHero]:
	var living: Array[BattleHero] = []
	for slot in roster.values():
		if slot.alive():
			living.append(slot.actor)
	return living


func _target_valid(card: BattleCard, point: Vector2) -> bool:
	if card is not CompositionCard:
		return super(card, point)
	if not _offer_is_valid(card) or not BattleBounds.has_point(point):
		return false
	if card.action == CompositionCard.Action.UPGRADE:
		var slot := roster[card.hero_class.id]
		return point.is_equal_approx(slot.actor.global_position) or _hero_at(point) == slot.actor
	return enemies.is_spawn_clear(point)


func _apply_card(card: BattleCard, point: Vector2) -> void:
	if card is not CompositionCard:
		super(card, point)
		return
	var slot: Slot = roster.get(card.hero_class.id)
	match card.action:
		CompositionCard.Action.RECRUIT:
			var actor := _create_actor(card.hero_class, 1, point)
			roster[card.hero_class.id] = Slot.new(card.hero_class, actor)
		CompositionCard.Action.UPGRADE:
			slot.rank += 1
			slot.actor.upgrade(slot.rank)
		CompositionCard.Action.REVIVE:
			var previous := slot.actor
			slot.actor = _create_actor(slot.definition, slot.rank, point)
			slot.actor.health.take_damage(slot.actor.health.maximum * 0.50)
			if slot.definition == protagonist:
				_hero = slot.actor
				hero = _hero.visual
			previous.queue_free()
	_update_hud()


func _actor_departed(actor: BattleHero) -> void:
	super(actor)
	_update_hud()


func _update_hud() -> void:
	if roster.is_empty() or _tower_health == null:
		super()
		return
	_displayed_hits = enemies.hits_caused
	var summary := tr("COMPOSE_STATUS") % [ceili(_tower_health.current), enemies.deaths]
	if _round_won:
		summary += " · " + tr("COMBAT_VICTORY")
	elif _finished:
		summary += " · " + tr("COMBAT_DEFEAT")
	counters.text = summary
	var lines := PackedStringArray([tr("COMPOSE_ROSTER") % [roster.size(), _hero_limit()]])
	for slot in roster.values():
		var class_name_text := tr(HeroConfig.name_key(slot.definition.id))
		var status := tr("COMPOSE_HP") % ceili(slot.actor.health.current) if slot.alive() else tr("COMPOSE_FALLEN")
		lines.append(tr("COMPOSE_SLOT") % [class_name_text, slot.rank, status])
	var text := "\n".join(lines)
	if roster_label.text != text:
		roster_label.text = text


func _draw() -> void:
	if _preview_card is not CompositionCard:
		super()
		return
	if not BattleBounds.has_point(_preview_point):
		return
	var card := _preview_card as CompositionCard
	var anchor := _preview_point
	if card.action == CompositionCard.Action.UPGRADE:
		var slot: Slot = roster.get(card.hero_class.id)
		if slot != null and slot.alive():
			anchor = slot.actor.position
	var color := Color("#a9df9b") if _target_valid(card, _preview_point) else Color("#e49a81")
	draw_polyline(GroundArea.outline(anchor, 24.0), color, 2.0, true)
