extends RefCounted

const Ledger := preload("res://scripts/stages/run_ledger.gd")
const Costs := [10, 20, 35, 55, 80]
const Categories := ["attack", "vitality", "attack_speed", "skill_recovery", "attack_range", "skill_power"]
const Rates := {"attack": 0.02, "vitality": 0.04, "attack_speed": 0.02, "skill_recovery": 0.02, "attack_range": 0.01, "skill_power": 0.03}

static func points(levels: Dictionary) -> int:
	var total := 0
	for category in Categories:
		total += clampi(int(levels.get(category, 0)), 0, 5)
	return total

static func available(category: String, levels: Dictionary) -> bool:
	return category in Categories and (category not in ["skill_recovery", "skill_power"] or points(levels) >= 3)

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
	if not available(category, levels):
		return ERR_UNAVAILABLE
	var level := int(levels.get(category, 0))
	if level >= Costs.size() or int(state["balances"].get(hero_id, 0)) < Costs[level]:
		return ERR_UNAVAILABLE
	return Ledger.commit_run("mastery_" + hero_id + "_" + category + "_" + str(level + 1),
		{"mastery_hero": hero_id, "mastery_category": category, "mastery_level": level + 1})
