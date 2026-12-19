extends RefCounted

const Ledger := preload("res://scripts/stages/run_ledger.gd")
const Costs := [10, 20, 35, 55, 80]
const Categories := ["attack", "vitality"]
const Rates := {"attack": 0.02, "vitality": 0.04}

static func snapshot() -> Dictionary:
	var totals := Ledger.totals()
	var levels: Dictionary = totals["mastery"]
	var balances: Dictionary = totals["souls"].duplicate()
	for hero_id in levels:
		for category in Categories:
			var level := int(levels[hero_id].get(category, 0))
			for i in range(level):
				balances[hero_id] = int(balances.get(hero_id, 0)) - Costs[i]
	return {"levels": levels, "balances": balances}

static func purchase(hero_id: String, category: String) -> Error:
	if category not in Categories:
		return ERR_INVALID_PARAMETER
	var state := snapshot()
	var levels: Dictionary = state["levels"].get(hero_id, {})
	var level := int(levels.get(category, 0))
	if level >= Costs.size() or int(state["balances"].get(hero_id, 0)) < Costs[level]:
		return ERR_UNAVAILABLE
	return Ledger.commit_run("mastery_" + hero_id + "_" + category + "_" + str(level + 1),
		{"mastery_hero": hero_id, "mastery_category": category, "mastery_level": level + 1})
