extends RefCounted

const Ledger := preload("res://scripts/stages/run_ledger.gd")
const Species := preload("res://data/enemies/species_catalog.tres")
const Thresholds := [100, 250, 500]
const Bonuses := [0.0, 0.005, 0.01, 0.02]
const Attributes := {"goblin_warrior":"attack","goblin_assassin":"attack","bone_spider":"attack","werewolf":"attack","skeleton_crawler":"attack","headless_warrior":"attack","undead_hound":"attack","purple_insect_demon":"attack","skeleton_butcher":"attack","orc_warrior":"attack","goblin_archer":"tower_attack","kobold_archer":"tower_attack","goblin_mage":"tower_attack","skeleton_dagger_thrower":"tower_attack","plague_doctor":"tower_attack","sorcerer":"tower_attack","frost_wraith":"tower_attack","lantern_wraith":"tower_attack","skeletal_bishop":"tower_attack","skeleton_chain_whipper":"tower_attack","skeleton_warrior":"tower_hp","mushroom_monster":"tower_hp","spiked_toad":"tower_hp","cursed_scarecrow":"tower_hp","skull_crab":"tower_hp","coffin_slug":"tower_hp","spectral_jellyfish":"tower_hp","branch_golem":"tower_hp","evil_treant":"tower_hp","crystal_beast":"tower_hp"}

# Preserve the three original rewards; new species use half the original rate.
static func bonus(id: String, mastery_rank: int) -> float:
	var scale := 1.0 if id in ["goblin_warrior", "goblin_archer", "skeleton_warrior"] else 0.5
	return float(Bonuses[clampi(mastery_rank, 0, 3)]) * scale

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
			bonuses[attribute] += bonus(id, rank(int(kills.get(id, 0))))
	return {"kills":kills, "bonuses":bonuses}
