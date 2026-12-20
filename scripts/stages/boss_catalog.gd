extends RefCounted

# V1 runtime baseline; not yet a playable boss implementation.
const Entries := [
	{"id":"varkhan","order":1,"depth":1,"minimum_max_energy":4,"tier":"lesser","hp":150,"attack":1.5,"interval":1.5,"speed":35,"reach":48,"specials":["cleave"],"visual_scale":1.5},
	{"id":"ghorvak","order":2,"depth":2,"minimum_max_energy":5,"tier":"lesser","hp":165,"attack":1.8,"interval":1.45,"speed":40,"reach":48,"specials":["charge"],"visual_scale":1.5},
	{"id":"morghast","order":3,"depth":2,"minimum_max_energy":5,"tier":"lesser","hp":180,"attack":2,"interval":1.6,"speed":30,"reach":48,"specials":["roots"],"visual_scale":1.5},
	{"id":"zyrax","order":4,"depth":3,"minimum_max_energy":6,"tier":"greater","hp":360,"attack":2.2,"interval":1.4,"speed":48,"reach":48,"specials":["cleave","pool"],"visual_scale":1.5},
	{"id":"dolmorr","order":5,"depth":3,"minimum_max_energy":6,"tier":"greater","hp":375,"attack":2.6,"interval":1.7,"speed":30,"reach":48,"specials":["self_circle","roots"],"visual_scale":1.5},
	{"id":"nethrion","order":6,"depth":4,"minimum_max_energy":7,"tier":"greater","hp":390,"attack":2.8,"interval":1.55,"speed":34,"reach":48,"specials":["cluster_circle","reinforcements"],"visual_scale":1.5},
	{"id":"aureth","order":7,"depth":4,"minimum_max_energy":7,"tier":"supreme","hp":600,"attack":3,"interval":1.3,"speed":45,"reach":48,"specials":["cleave","sequence","annulus"],"visual_scale":1.5},
	{"id":"thal_zerath","order":8,"depth":5,"minimum_max_energy":8,"tier":"supreme","hp":650,"attack":3.2,"interval":1.45,"speed":38,"reach":48,"specials":["pool","priority","reinforcements"],"visual_scale":1.5},
	{"id":"demon_lord","order":9,"depth":5,"minimum_max_energy":8,"tier":"final","hp":1200,"attack":3.5,"interval":1.5,"speed":35,"reach":56,"specials":["random_circle","self_circle"],"visual_scale":3}
]

static func definition(id: String) -> Dictionary:
	for entry in Entries:
		if entry["id"] == id:
			return entry.duplicate(true)
	return {}


static func varkhan_species() -> EnemySpecies:
	var entry := definition("varkhan")
	var stats := EnemyStats.new()
	stats.max_hp = int(entry["hp"])
	stats.attack_damage = float(entry["attack"])
	stats.attack_interval = float(entry["interval"])
	stats.move_speed = float(entry["speed"])
	stats.attack_reach = float(entry["reach"])
	var species := EnemySpecies.new()
	species.id = &"varkhan"
	species.kind = EnemySpecies.Kind.BOSS
	species.runtime = EnemySpecies.Runtime.PROVISIONAL_BOSS
	species.legacy_sheet = preload("res://assets/runtime/bosses/varkhan.png")
	species.visual_scale = float(entry["visual_scale"])
	species.catalog_stats = stats
	return species
