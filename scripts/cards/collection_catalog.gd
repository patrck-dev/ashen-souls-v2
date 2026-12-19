extends RefCounted

const Reference := preload("res://data/cards/test_loadout.tres")
const StageRanks := {"first_stage": 1, "knight_path_a": 2, "knight_path_b": 3}

static func unlocked_rank(hero_id: String, completed: Dictionary) -> int:
	var rank := 1
	if hero_id == "knight":
		for stage_id in StageRanks:
			if completed.has(stage_id):
				rank = maxi(rank, StageRanks[stage_id])
	return rank

static func definition(hero_id: String, rank: int) -> BattleCard:
	if hero_id != "knight" or rank < 1 or rank > 3:
		return null
	var card: BattleCard = Reference.pool[rank - 1].duplicate()
	card.id = StringName("knight_card_" + str(rank))
	return card

static func eligible(hero_id: String, protagonist: String, completed: Dictionary, energy_limit: int) -> Array[BattleCard]:
	var result: Array[BattleCard] = []
	var limit := 5 if hero_id == protagonist else unlocked_rank(hero_id, completed)
	for rank in range(1, limit + 1):
		var card := definition(hero_id, rank)
		if card != null and card.cost <= energy_limit:
			result.append(card)
	return result
