extends "res://scripts/composition_sample.gd"

signal completed(result: Dictionary)

const CollectionCatalog := preload("res://scripts/cards/collection_catalog.gd")
const Ledger := preload("res://scripts/stages/run_ledger.gd")

const BestiaryStore := preload("res://scripts/stages/bestiary.gd")
const GlobalMasteryStore := preload("res://scripts/stages/global_mastery.gd")
const HeroMasteryStore := preload("res://scripts/stages/hero_mastery.gd")
var _mastery_snapshot: Dictionary = {}

var _run_seconds := 0.0
var _kills: Dictionary = {}
var _reported := false

func _ready() -> void:
	_mastery_snapshot = HeroMasteryStore.snapshot()["levels"]
	loadout = loadout.duplicate() as CardLoadout
	var global_state := GlobalMasteryStore.snapshot()
	loadout.hand_limit = global_state["hand"]
	loadout.energy_limit = global_state["energy"]
	loadout.essence_per_energy = global_state["essence"]
	global_tower_hp_multiplier = global_state["hp"]
	global_tower_attack_multiplier = global_state["attack"]
	var bestiary_bonuses: Dictionary = BestiaryStore.snapshot()["bonuses"]
	bestiary_hero_attack_bonus = float(bestiary_bonuses["attack"])
	global_tower_hp_multiplier *= 1.0 + float(bestiary_bonuses["tower_hp"])
	global_tower_attack_multiplier *= 1.0 + float(bestiary_bonuses["tower_attack"])
	loadout.pool = CollectionCatalog.eligible("knight", "knight", Ledger.totals()["completed"], loadout.energy_limit)
	loadout.initial_hand = loadout.pool.slice(0, 2)
	super()
	enemies.enemy_defeated.connect(_record_kill)
	spawn_button.hide()

func _mastery_for(definition: HeroConfig) -> Dictionary:
	return _mastery_snapshot.get(String(definition.id), {})

func _physics_process(delta: float) -> void:
	if not _finished and not _selection_holds_combat():
		_run_seconds += delta
	super(delta)

func _record_kill(enemy: Enemy) -> void:
	if not _finished and enemy.species.bestiary_eligible:
		var key := String(enemy.species.id)
		_kills[key] = int(_kills.get(key, 0)) + 1

func _end_battle() -> void:
	super()
	if _reported:
		return
	_reported = true
	var souls := {}
	if _round_won:
		for key in roster:
			souls[String(key)] = 1
	var waves_completed := director.wave_index
	if director.phase == WaveDirector.Phase.INTERMISSION or director.phase == WaveDirector.Phase.CLEANUP or _round_won:
		waves_completed += 1
	var result := {"stage": String(stage.id), "won": _round_won,
		"seconds": int(_run_seconds), "waves": waves_completed,
		"wave_total": stage.waves.size(), "kills": _kills.duplicate(),
		"souls": souls, "ashes": 20 if _round_won else 0}
	call_deferred("_emit_completed", result)

func _emit_completed(result: Dictionary) -> void:
	completed.emit(result)
