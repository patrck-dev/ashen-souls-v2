extends RefCounted

const Definitions: ThemeCardCatalog = preload("res://data/cards/thematic_catalog.tres")
const Classes := ["alchemist", "archer", "assassin", "barbarian", "bard", "cleric", "druid",
	"firemage", "guardian", "knight", "lancer", "mage", "necromancer", "paladin"]
const LastRank := 5

static var _by_id: Dictionary[StringName, BattleCard] = {}
static var _field_by_id: Dictionary[StringName, FieldCard] = {}


static func field_definition(hero_id: String, rank: int) -> FieldCard:
	if _field_by_id.is_empty():
		for card in Definitions.field_cards:
			_field_by_id[card.id] = card
	return _field_by_id.get(StringName(hero_id + "_card_" + str(rank)))


static func definition(hero_id: String, rank: int) -> BattleCard:
	if _by_id.is_empty():
		for card in Definitions.cards:
			_by_id[card.id] = card
	return _by_id.get(StringName(hero_id + "_card_" + str(rank)))


static func unlocked_rank(hero_id: String, completed: Dictionary) -> int:
	if definition(hero_id, 1) == null:
		return 0
	var highest := 1
	for rank in range(2, LastRank + 1):
		var card := definition(hero_id, rank)
		if card != null and not card.unlock_stage.is_empty() and completed.get(String(card.unlock_stage), false):
			highest = rank
	return highest


static func eligible(hero_id: String, temporary_protagonist: String, completed: Dictionary, energy_limit: int,
		first_card_free := false) -> Array[BattleCard]:
	var result: Array[BattleCard] = []
	var limit := LastRank if hero_id == temporary_protagonist else unlocked_rank(hero_id, completed)
	for rank in range(1, limit + 1):
		var card := definition(hero_id, rank)
		if card != null and (card.cost <= energy_limit or first_card_free):
			result.append(card)
	return result
