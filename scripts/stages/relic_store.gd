extends RefCounted

const Ledger := preload("res://scripts/stages/run_ledger.gd")
const Path := "user://v2_vertical_slice_runs/relic_equipment.cfg"
const Id := "ember_crown"

static func unlocked() -> bool:
	return Ledger.totals()["completed"].has("boss_varkhan")

static func equipped() -> Array[String]:
	var result: Array[String] = []
	var config := ConfigFile.new()
	if unlocked() and config.load(Path) == OK and config.get_value("relics", "ember_crown", false):
		result.append(Id)
	return result

static func set_equipped(value: bool) -> Error:
	if value and not unlocked():
		return ERR_UNAVAILABLE
	var err := DirAccess.make_dir_recursive_absolute(Ledger.Directory)
	if err != OK:
		return err
	var config := ConfigFile.new()
	config.set_value("relics", "ember_crown", value)
	err = config.save(Path + ".tmp")
	if err != OK:
		return err
	return DirAccess.rename_absolute(Path + ".tmp", Path)
