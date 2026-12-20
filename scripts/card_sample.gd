extends "res://scripts/wave_sample.gd"

@export var loadout: CardLoadout

var current_offers: Array[BattleCard] = []
var _offered: BattleCard
var _awaiting_choice := false
var _last_offered_wave := -1


func _ready() -> void:
	super()
	_bind_card_combat($CardHUD, loadout)
	card_hud.choice_pressed.connect(_choose)
	card_hud.replacement_pressed.connect(_replace)
	card_hud.selection_back.connect(_back)


func _start_studio_validation() -> void:
	var suite: Node = load("res://tests/card_smoke.gd").new()
	add_child.call_deferred(suite)


func _physics_process(delta: float) -> void:
	if not _selection_holds_combat():
		super(delta)
		_advance_field_cards(delta)


func _selection_holds_combat() -> bool:
	return _awaiting_choice and director.phase == WaveDirector.Phase.INTERMISSION \
		and director.interval_left <= 0.000001


func _hero_hover_allowed() -> bool:
	return super() and not _awaiting_choice


func _unhandled_input(event: InputEvent) -> void:
	if _selection_holds_combat():
		return
	super(event)


func _sync_phase() -> void:
	super()
	if cards == null or director.phase != WaveDirector.Phase.INTERMISSION:
		return
	if _last_offered_wave != director.wave_index:
		_last_offered_wave = director.wave_index
		current_offers = _offers_for_interval()
		if not current_offers.is_empty():
			_awaiting_choice = true
			director.intermission_can_end = false
			card_hud.offer(current_offers)
			_refresh_cards()
	if _selection_holds_combat():
		phase_label.text = "CARD_WAITING"


func _choose(card: BattleCard) -> void:
	if not _awaiting_choice or _finished or not current_offers.has(card):
		return
	if not _offer_is_valid(card):
		_refresh_offer()
		return
	if cards.hand.size() < cards.config.hand_limit:
		card_hud.prepare_reward(cards.hand.size())
	if cards.add_choice(card):
		_finish_choice()
	else:
		_offered = card
		card_hud.replace(cards.hand, card)


func _replace(slot: int) -> void:
	if not _awaiting_choice or _finished or _offered == null:
		return
	if not _offer_is_valid(_offered):
		_refresh_offer()
	else:
		card_hud.prepare_reward(slot)
		if cards.add_choice(_offered, slot):
			_finish_choice()


func _back() -> void:
	if _awaiting_choice and not _finished:
		_offered = null
		card_hud.offer(current_offers)


func _offers_for_interval() -> Array[BattleCard]:
	return cards.offers(director.wave_index)


func _offer_is_valid(_card: BattleCard) -> bool:
	return true


func _refresh_offer() -> void:
	_offered = null
	current_offers = _offers_for_interval()
	if current_offers.is_empty():
		_finish_choice()
	else:
		card_hud.offer(current_offers)


func _finish_choice() -> void:
	_awaiting_choice = false
	_offered = null
	current_offers.clear()
	director.intermission_can_end = true
	card_hud.close_offer()
	_refresh_cards()


func _cards_allowed() -> bool:
	return super() and not _awaiting_choice


func _target_valid(card: BattleCard, point: Vector2) -> bool:
	if card is FieldCard:
		return super(card, point)
	if not BattleBounds.has_point(point):
		return false
	match card.target:
		BattleCard.Target.ENEMY_AREA:
			for enemy in enemies.live_targets():
				if enemy.is_targetable() and GroundArea.contains(enemy.global_position, point, card.radius * card.radius):
					return true
		BattleCard.Target.HERO:
			var ally := _hero_at(point)
			return ally != null and _can_heal(ally.health, true)
		BattleCard.Target.TOWER:
			var sprite: Sprite2D = $Actors/Tower/Sprite2D
			return _can_heal(_tower_health, sprite.get_rect().has_point(sprite.to_local(point)))
	return false


func _can_heal(health: CombatHealth, inside: bool) -> bool:
	return inside and health.is_alive() and health.current < health.maximum


func _apply_card(card: BattleCard, point: Vector2) -> void:
	match card.target:
		BattleCard.Target.ENEMY_AREA:
			for index in range(enemies.count() - 1, -1, -1):
				var enemy := enemies.live_targets()[index]
				if enemy.is_targetable() and GroundArea.contains(enemy.global_position, point, card.radius * card.radius):
					enemy.receive_damage(card.amount)
			_area = HeroActionArea.new()
			_area.origin = point
			_area.shape = HeroSkill.Action.CIRCLE
			_area.radius = card.radius
			_area_left = 0.22
			queue_redraw()
		BattleCard.Target.HERO:
			_hero_at(point).health.heal(card.amount)
		BattleCard.Target.TOWER:
			_tower_health.heal(card.amount)


func _draw() -> void:
	super()
	if _preview_card is FieldCard:
		return
	if _preview_card == null or not BattleBounds.has_point(_preview_point):
		return
	var target := _preview_card.target
	var points: PackedVector2Array
	if target == BattleCard.Target.ENEMY_AREA:
		points = GroundArea.outline(_preview_point, _preview_card.radius)
	else:
		var ally := _hero_at(_preview_point)
		var anchor := tower.position if target == BattleCard.Target.TOWER else _preview_point
		if target == BattleCard.Target.HERO and ally != null:
			anchor = ally.position
		points = GroundArea.outline(anchor, 27.0 if target == BattleCard.Target.HERO else 48.0)
	var color := Color("#a9df9b") if _target_valid(_preview_card, _preview_point) else Color("#e49a81")
	draw_polyline(points, color, 2.0, true)


func _end_battle() -> void:
	super()
	_clear_field_card_effects(true)
	_awaiting_choice = false
	current_offers.clear()
	card_hud.close_offer()
	_refresh_cards()
