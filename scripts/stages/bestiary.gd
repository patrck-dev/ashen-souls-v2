extends RefCounted

const Ledger := preload("res://scripts/stages/run_ledger.gd")
const Species := preload("res://data/enemies/species_catalog.tres")
const Thresholds := [100, 250, 500]
const Bonuses := [0.0, 0.005, 0.01, 0.02]
const Attributes := {"goblin_warrior":"attack", "goblin_archer":"tower_attack", "skeleton_warrior":"tower_hp"}

static func stage_progress(kills: int, index: int) -> int:
	var previous := 0
	for i in range(index):
		previous += int(Thresholds[i])
	return clampi(kills - previous, 0, int(Thresholds[index]))

static func rank(kills: int) -> int:
	var result := 0
	for i in Thresholds.size():
		if stage_progress(kills, i) == int(Thresholds[i]):
			result += 1
	return result

static func snapshot() -> Dictionary:
	var kills: Dictionary = Ledger.totals()["kills"]
	var bonuses := {"attack":0.0, "tower_attack":0.0, "tower_hp":0.0}
	for species in Species.lightweight_pool:
		var id := String(species.id)
		if species.bestiary_eligible and Attributes.has(id):
			var attribute: String = Attributes[id]
			bonuses[attribute] += Bonuses[rank(int(kills.get(id, 0)))]
	return {"kills":kills, "bonuses":bonuses}
