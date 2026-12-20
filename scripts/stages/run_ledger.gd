extends RefCounted
## Isolated vertical-slice ledger. Each completed run is an immutable transaction.
const Directory := "user://v2_vertical_slice_runs"

static func commit_run(id: String, result: Dictionary) -> Error:
	var err := DirAccess.make_dir_recursive_absolute(Directory)
	if err != OK:
		return err
	var path := Directory.path_join(id + ".cfg")
	if FileAccess.file_exists(path):
		var existing := ConfigFile.new()
		if existing.load(path) != OK or existing.get_value("run", "result", {}) != result:
			return ERR_INVALID_DATA
		return OK
	var config := ConfigFile.new()
	config.set_value("run", "result", result)
	var temporary := path + ".tmp"
	err = config.save(temporary)
	if err != OK:
		return err
	return DirAccess.rename_absolute(temporary, path)

static func totals() -> Dictionary:
	var output := {"kills": {}, "souls": {}, "victories": 0, "completed": {}, "mastery": {}, "global_mastery": {}, "ashes": 0}
	if not DirAccess.dir_exists_absolute(Directory):
		return output
	for filename in DirAccess.get_files_at(Directory):
		if not filename.ends_with(".cfg") or filename == "relic_equipment.cfg":
			continue
		var config := ConfigFile.new()
		if config.load(Directory.path_join(filename)) != OK:
			continue
		var result: Dictionary = config.get_value("run", "result", {})
		if result.has("global_node"):
			output["global_mastery"][String(result["global_node"])] = true
			continue
		if result.has("mastery_hero"):
			var hero_id := String(result["mastery_hero"])
			var category_id := String(result.get("mastery_category", ""))
			var level := int(result.get("mastery_level", 0))
			if category_id in ["attack", "vitality", "attack_speed", "skill_recovery", "attack_range", "skill_power"] and level >= 1 and level <= 5:
				if not output["mastery"].has(hero_id):
					output["mastery"][hero_id] = {}
				var levels: Dictionary = output["mastery"][hero_id]
				levels[category_id] = maxi(int(levels.get(category_id, 0)), level)
			continue
		for category in ["kills", "souls"]:
			var counts: Dictionary = result.get(category, {})
			for key in counts:
				output[category][key] = int(output[category].get(key, 0)) + int(counts[key])
		if result.get("won", false):
			output["victories"] += 1
			output["ashes"] += int(result.get("ashes", 0))
			var stage_id := String(result.get("stage", ""))
			if not stage_id.is_empty():
				output["completed"][stage_id] = true
	return output
