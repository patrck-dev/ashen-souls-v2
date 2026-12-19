extends Node2D
## Amostra de integração da V2-00. A torre de teste é invulnerável.

const EnemyGroup := preload("res://scripts/combat/lightweight_enemy_group.gd")
const Enemy := preload("res://scripts/combat/lightweight_enemy.gd")
const Knight: HeroConfig = preload("res://data/heroes/knight.tres")
const Catalog: EnemySpeciesCatalog = preload("res://data/enemies/species_catalog.tres")

@onready var enemies: EnemyGroup = $Actors/Enemies
@onready var effects: DeathEffects = $Actors/DeathEffects
@onready var hero: HeroAnimationPlayer = $Actors/HeroPreview
@onready var tower: StaticBody2D = $Actors/Tower
@onready var projectiles: Node2D = $Actors/Projectiles
@onready var counters: Label = $HUD/Panel/Row/Counters
@onready var spawn_button: Button = $HUD/Panel/Row/Spawn
@onready var defeat_button: Button = $HUD/Panel/Row/Defeat

var _tower_target: LightweightEnemyTarget
var _shots: Array[CombatProjectile] = []
var _displayed_hits := -1


func _ready() -> void:
	var window := get_window()
	if not window.is_embedded() and DisplayServer.get_name() != "headless":
		var usable_area := DisplayServer.screen_get_usable_rect(window.current_screen)
		if usable_area.has_area():
			window.min_size = Vector2i(960, 540).min(usable_area.size)
	var shape: RectangleShape2D = $Actors/Tower/Footprint.shape
	var footprint := Rect2(tower.position - shape.size * 0.5, shape.size)
	_tower_target = LightweightEnemyTarget.new(tower.position, 0.0, 100, true)
	enemies.set_tower(footprint, _tower_target)
	enemies.common_collisions = true
	enemies.congestion_aware = true
	enemies.live_limit = 48
	enemies.death_effects = effects
	enemies.ranged_attack.connect(_launch_ranged)
	enemies.enemy_added.connect(_population_changed)
	enemies.enemy_defeated.connect(_population_changed)
	spawn_button.pressed.connect(spawn_group)
	defeat_button.pressed.connect(_defeat_group)
	hero.setup(Knight)
	if "--studio-validate" not in OS.get_cmdline_user_args():
		_start_demo()
	else:
		_start_studio_validation()
	_update_hud()


func _start_studio_validation() -> void:
	var suite: Node = load("res://tests/foundation_smoke.gd").new()
	add_child.call_deferred(suite)


func _start_demo() -> void:
	spawn_group()


func _physics_process(delta: float) -> void:
	enemies.advance(delta)
	for index in range(_shots.size() - 1, -1, -1):
		var shot := _shots[index]
		if not is_instance_valid(shot):
			_shots.remove_at(index)
			continue
		shot.advance(delta)
		if shot.is_queued_for_deletion():
			_shots.remove_at(index)
	effects.advance_enemies(delta)
	_tick_preview(delta)
	if _displayed_hits != enemies.hits_caused:
		_update_hud()


func _tick_preview(delta: float) -> void:
	hero.tick(delta, false)


func spawn_group() -> void:
	var species := Catalog.lightweight_pool
	for row in range(3):
		for column in range(8):
			var point := Vector2(402 + 68 * column, 175 + 54 * row)
			var entry := species[(row * 8 + column) % species.size()]
			enemies.spawn(entry, point, 1, entry.catalog_stats)


func _defeat_group() -> void:
	enemies.damage_all(999.0)


func _launch_ranged(enemy: Enemy, target: LightweightEnemyTarget) -> void:
	var shot := CombatProjectile.new()
	shot.fixed = true
	shot.speed = 270.0
	shot.destination = target.position
	shot.impact = _resolve_ranged.bind(target, enemy.stats.attack_damage, -enemy.spawn_id)
	projectiles.add_child(shot)
	shot.global_position = enemy.impact_position()
	_shots.append(shot)


func _resolve_ranged(_target: CombatTarget, _point: Vector2, target: LightweightEnemyTarget,
		damage: float, source_id: int) -> void:
	enemies.resolve_projectile_hit(target, damage, source_id)


func _population_changed(_enemy: Enemy) -> void:
	_update_hud()


func _update_hud() -> void:
	_displayed_hits = enemies.hits_caused
	counters.text = tr("FOUNDATION_COUNTS") % [enemies.count(), enemies.deaths, _displayed_hits]
