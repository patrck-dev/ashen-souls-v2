extends "res://scripts/combat_sample.gd"

@export var field_card_arena := Rect2(12, 12, 1256, 696)
@export_range(1.0, 150.0, 1.0) var field_trap_contact_radius := 18.0
@export_range(1.0, 300.0, 1.0) var field_trap_blast_radius := 54.0

var card_hud: CardHud
var cards: CardState
var _preview_card: BattleCard
var _preview_point: Vector2
var _field_executor: FieldCardExecutor
var _field_vfx: FieldCardVfx
var _area_indicator: FieldCardAimIndicator


func _bind_card_combat(hud: CardHud, loadout: CardLoadout) -> void:
	card_hud = hud
	cards = CardState.new(loadout)
	cards.changed.connect(_refresh_cards)
	enemies.enemy_defeated.connect(_gain_essence)
	card_hud.drop.evaluate = _can_drop_card
	card_hud.drop.play = _play_card
	card_hud.drop.preview = _preview
	card_hud.drop.automatic_target = _automatic_card_target
	_refresh_cards()


func _advance_field_cards(delta: float) -> void:
	if _field_executor != null and not _finished:
		cards.begin_essence_batch()
		_field_executor.advance(delta)
		cards.end_essence_batch()
	if _field_vfx != null:
		_field_vfx.advance(delta)


func _hero_hover_allowed() -> bool:
	return super() and (card_hud == null or not card_hud.drop.drag_active)


func _gain_essence(_enemy: Enemy) -> void:
	if not _finished:
		cards.gain_essence()


func _cards_allowed() -> bool:
	return not _finished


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
	return card is FieldCard and _field_cards().can_confirm(card, point, field_card_arena)


func _apply_card(_card: BattleCard, _point: Vector2) -> void:
	pass


func _preview(card: BattleCard, point: Vector2) -> void:
	_preview_card = card
	_preview_point = _to_world(point)
	_update_area_indicator()
	queue_redraw()


func _field_cards() -> FieldCardExecutor:
	if _field_executor == null:
		_field_vfx = FieldCardVfx.new()
		$Actors.add_child(_field_vfx)
		_field_executor = FieldCardExecutor.new(enemies, _field_roster, _tower_health, $Actors/Tower/Sprite2D,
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


func _update_area_indicator() -> void:
	if _preview_card is not FieldCard or not field_card_arena.has_point(_preview_point):
		if is_instance_valid(_area_indicator):
			_area_indicator.hide()
		return
	if not is_instance_valid(_area_indicator):
		_area_indicator = FieldCardAimIndicator.new()
		_area_indicator.z_index = -1
		add_child(_area_indicator)
	var area := FieldCardArea.new(field_card_arena, _preview_point, _preview_card.arena_percent)
	_area_indicator.fill = _preview_card.area_selection_color()
	_area_indicator.present(area)


func _clear_field_card_effects(finish_visuals := false) -> void:
	if _field_executor != null:
		_field_executor.clear(finish_visuals)
	if card_hud != null:
		card_hud.drop.cancel_drag()
