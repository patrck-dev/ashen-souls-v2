extends RefCounted

const Ledger := preload("res://scripts/stages/run_ledger.gd")
const Nodes := [
	{"id":"hand", "parent":"", "cost":20, "point":Vector2(0.22,0.30), "color":"#d5a75c"},
	{"id":"energy", "parent":"", "cost":20, "point":Vector2(0.62,0.50), "color":"#72b8e8"},
	{"id":"energy_2", "parent":"energy", "cost":20, "point":Vector2(0.74,0.5), "color":"#72b8e8"},
	{"id":"energy_3", "parent":"energy_2", "cost":20, "point":Vector2(0.86,0.5), "color":"#72b8e8"},
	{"id":"energy_4", "parent":"energy_3", "cost":20, "point":Vector2(0.86,0.27), "color":"#72b8e8"},
	{"id":"energy_5", "parent":"energy_4", "cost":20, "point":Vector2(0.74,0.12), "color":"#72b8e8"} ,
	{"id":"essence", "parent":"", "cost":20, "point":Vector2(0.22,0.72), "color":"#9bd6b0"},
	{"id":"tower_hp", "parent":"", "cost":20, "point":Vector2(0.78,0.72), "color":"#d18d79"},
	{"id":"tower_attack", "parent":"tower_hp", "cost":20, "point":Vector2(0.92,0.88), "color":"#d18d79"}
]

static func snapshot() -> Dictionary:
	var totals := Ledger.totals()
	var owned: Dictionary = totals["global_mastery"]
	var balance := int(totals["ashes"])
	for node in Nodes:
		if owned.has(node["id"]):
			balance -= int(node["cost"])
	var energy_capacity := 3
	for id in ["energy", "energy_2", "energy_3", "energy_4", "energy_5"]:
		if not owned.has(id):
			break
		energy_capacity += 1
	return {"owned":owned, "balance":balance, "hand":4 if owned.has("hand") else 3,
		"energy":energy_capacity, "essence":3 if owned.has("essence") else 4,
		"hp":1.05 if owned.has("tower_hp") else 1.0, "attack":1.05 if owned.has("tower_attack") else 1.0}

static func available(node: Dictionary, state: Dictionary) -> bool:
	return not state["owned"].has(node["id"]) and (node["parent"] == "" or state["owned"].has(node["parent"]))

static func purchase(id: String) -> Error:
	var state := snapshot()
	for node in Nodes:
		if node["id"] == id:
			if not available(node, state) or int(state["balance"]) < int(node["cost"]):
				return ERR_UNAVAILABLE
			return Ledger.commit_run("global_" + id, {"global_node":id})
	return ERR_INVALID_PARAMETER
