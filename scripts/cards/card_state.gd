class_name CardState
extends RefCounted

signal changed

var config: CardLoadout
var energy: int
var essence: int
var hand: Array[BattleCard]
var _playing := false
var _essence_batch_depth := 0
var _essence_batch_changed := false
var first_card_free := false
var energy_unlimited := false
var diagnostics_enabled := false
var diagnostic_essence_wasted := 0
var diagnostic_energy_generated := 0
var diagnostic_energy_spent := 0
var diagnostic_cards: Array[String] = []


func _init(loadout: CardLoadout) -> void:
	config = loadout
	energy = mini(config.initial_energy, config.energy_limit)
	hand = config.initial_hand.slice(0, config.hand_limit)


func gain_essence() -> void:
	if energy >= config.energy_limit:
		if diagnostics_enabled:
			diagnostic_essence_wasted += 1
		return
	essence += 1
	if essence >= config.essence_per_energy:
		essence = 0
		energy += 1
		if diagnostics_enabled:
			diagnostic_energy_generated += 1
	if _playing:
		return
	if _essence_batch_depth > 0:
		_essence_batch_changed = true
	else:
		changed.emit()


func begin_essence_batch() -> void:
	_essence_batch_depth += 1


func end_essence_batch() -> void:
	_essence_batch_depth -= 1
	if _essence_batch_depth == 0 and _essence_batch_changed:
		_essence_batch_changed = false
		changed.emit()


func can_pay(slot: int, card: BattleCard) -> bool:
	return slot >= 0 and slot < hand.size() and card != null and hand[slot] == card \
		and (energy_unlimited or first_card_free or energy >= card.cost)


func play(slot: int, card: BattleCard, validate: Callable, apply: Callable) -> bool:
	if _playing or not can_pay(slot, card) or not validate.call(card):
		return false
	_playing = true
	if not energy_unlimited:
		if first_card_free:
			first_card_free = false
		else:
			energy -= card.cost
			if diagnostics_enabled:
				diagnostic_energy_spent += card.cost
	if diagnostics_enabled:
		diagnostic_cards.append(String(card.id))
	hand.remove_at(slot)
	apply.call(card)
	_playing = false
	changed.emit()
	return true


func refill_energy() -> void:
	energy = config.energy_limit
	essence = 0
	changed.emit()


func offers(intermission: int) -> Array[BattleCard]:
	var eligible: Array[BattleCard] = []
	var ids: Dictionary[StringName, bool] = {}
	for card in config.pool:
		if card != null and (card.cost <= config.energy_limit or first_card_free) and not ids.has(card.id):
			eligible.append(card)
			ids[card.id] = true
	var choices: Array[BattleCard] = []
	if eligible.is_empty():
		return choices
	for offset in mini(3, eligible.size()):
		choices.append(eligible[(intermission + offset) % eligible.size()])
	return choices


func add_choice(card: BattleCard, replacement := -1) -> bool:
	if hand.size() < config.hand_limit:
		hand.append(card)
	elif replacement >= 0 and replacement < hand.size():
		hand[replacement] = card
	else:
		return false
	changed.emit()
	return true
