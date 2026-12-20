extends "res://scripts/wave_sample.gd"

@export var loadout: CardLoadout
@export var field_card_arena := Rect2(12, 12, 1256, 696)
@export_range(1.0, 150.0, 1.0) var field_trap_contact_radius := 18.0
@export_range(1.0, 300.0, 1.0) var field_trap_blast_radius := 54.0
@onready var card_hud: CardHud = $CardHUD

var cards: CardState
var current_offers: Array[BattleCard] = []
var _offered: BattleCard
var _awaiting_choice := false
var _last_offered_wave := -1
var _preview_card: BattleCard
var _preview_point: Vector2
var _field_executor: FieldCardExecutor
var _field_vfx: FieldCardVfx


func _ready() -> void:
	super()
	cards = CardState.new(loadout)
	cards.changed.connect(_refresh_cards)
	enemies.enemy_defeated.connect(_gain_essence)
	card_hud.choice_pressed.connect(_choose)
	card_hud.replacement_pressed.connect(_replace)
	card_hud.selection_back.connect(_back)
	card_hud.drop.evaluate = _can_drop_card
	card_hud.drop.play = _play_card
	card_hud.drop.preview = _preview
	card_hud.drop.automatic_target = _automatic_card_target
	_refresh_cards()


func _start_studio_validation() -> void:
	var suite: Node = load("res://tests/card_smoke.gd").new()
	add_child.call_deferred(suite)


func _physics_process(delta: float) -> void:
	if not _selection_holds_combat():
		super(delta)
		if _field_executor != null and not _finished:
			cards.begin_essence_batch()
			_field_executor.advance(delta)
			cards.end_essence_batch()
			_field_vfx.advance(delta)


func _selection_holds_combat() -> bool:
	return _awaiting_choice and director.phase == WaveDirector.Phase.INTERMISSION \
		and director.interval_left <= 0.000001


func _hero_hover_allowed() -> bool:
	return super() and not _awaiting_choice and (not is_instance_valid(card_hud) or not card_hud.drop.drag_active)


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


func _gain_essence(_enemy: Enemy) -> void:
	if not _finished:
		cards.gain_essence()


func _cards_allowed() -> bool:
	return not _finished and not _awaiting_choice


func _refresh_cards() -> void:
	card_hud.refresh(cards, _cards_allowed())


func _to_world(point: Vector2) -> Vector2:
	return get_canvas_transform().affine_inverse() * point


func _can_drop_card(slot: int, card: BattleCard, point: Vector2) -> bool:
	return _cards_allowed() and cards.can_pay(slot, card) and _target_valid(card, _to_world(point))


func _play_card(slot: int, card: BattleCard, point: Vector2) -> bool:
	if not _cards_allowed():
		return false
	var world_point := _to_world(point)
	if card is FieldCard:
		if not cards.can_pay(slot, card):
			return false
		var executor := _field_cards()
		var cast := executor.prepare(card, world_point, field_card_arena)
		return cards.play(slot, card, func(_card: BattleCard) -> bool: return cast != null,
			func(_card: BattleCard) -> void: executor.execute(cast))
	return cards.play(slot, card, _target_valid.bind(world_point), _apply_card.bind(world_point))


func _target_valid(card: BattleCard, point: Vector2) -> bool:
	if card is FieldCard:
		return _field_cards().can_confirm(card, point, field_card_arena)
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


func _preview(card: BattleCard, point: Vector2) -> void:
	if card is FieldCard:
		_field_cards()
	_preview_card = card
	_preview_point = _to_world(point)
	queue_redraw()


func _field_cards() -> FieldCardExecutor:
	if _field_executor == null:
		_field_vfx = FieldCardVfx.new()
		add_child(_field_vfx)
		_field_executor = FieldCardExecutor.new(enemies, _field_roster, _tower_health, tower,
			_field_spawn_clear, _spawn_field_skeleton, _field_vfx)
		_field_executor.trap_contact_radius = field_trap_contact_radius
		_field_executor.trap_blast_radius = maxf(field_trap_contact_radius, field_trap_blast_radius)
	return _field_executor


func _field_roster() -> Array[BattleHero]:
	var living: Array[BattleHero] = []
	for actor in _actors:
		if actor.config != Skeleton and actor.health.is_alive():
			living.append(actor)
	return living


func _field_spawn_clear(point: Vector2) -> bool:
	return field_card_arena.has_point(point) and enemies.is_spawn_clear(point)


func _spawn_field_skeleton(point: Vector2, duration: float) -> BattleHero:
	var skeleton := _create_actor(Skeleton, 1, $Actors.to_local(point))
	skeleton.lifetime = duration
	skeleton.field_summon = true
	return skeleton


func _automatic_card_target(card: BattleCard) -> Variant:
	if card is FieldCard:
		return get_canvas_transform() * field_card_arena.get_center()
	if has_method("_automatic_upgrade_target"):
		return call("_automatic_upgrade_target", card)
	return null


func _draw() -> void:
	super()
	if _preview_card is FieldCard:
		if field_card_arena.has_point(_preview_point):
			var area := FieldCardArea.new(field_card_arena, _preview_point, _preview_card.arena_percent)
			var points := area.outline()
			var valid := _field_executor != null and _field_executor.can_confirm(_preview_card, _preview_point, field_card_arena)
			var tint := Color("#a9df9b") if valid else Color("#e49a81")
			for index in points.size():
				points[index] = to_local(points[index])
			draw_polyline(points, tint, 2.0, true)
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
	if _field_executor != null:
		_field_executor.clear()
	_awaiting_choice = false
	current_offers.clear()
	card_hud.close_offer()
	card_hud.drop.cancel_drag()
	_refresh_cards()
