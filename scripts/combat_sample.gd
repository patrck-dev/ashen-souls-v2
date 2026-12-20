extends "res://scripts/foundation.gd"

const BattleBounds := Rect2(100, 120, 1080, 550)
const Skeleton: HeroConfig = preload("res://data/summons/necro_skeleton.tres")

var protagonist: HeroConfig = Knight
var _hero: BattleHero
var _actors: Array[BattleHero] = []
var bestiary_hero_attack_bonus := 0.0
var global_tower_hp_multiplier := 1.0
var global_tower_attack_multiplier := 1.0
var _tower_health: CombatHealth
const HeroDragHoldMs := 300
const HeroDragMinPixels := 8.0
var _dragging_hero: BattleHero
var _hero_press_ms: int
var _hero_press_screen: Vector2
var _hovered_hero: BattleHero
var _hero_cursor_active := false
var _area: HeroActionArea
var _area_left: float
var _finished := false
var _tower_cooldown: float


func _ready() -> void:
	super()
	$HUD/Panel/Row/Title.text = "COMBAT_TITLE"
	spawn_button.text = "COMBAT_RESTART"
	spawn_button.pressed.disconnect(spawn_group)
	spawn_button.pressed.connect(_restart)
	defeat_button.hide()
	var starting_point := hero.position
	hero.queue_free()
	_hero = _create_actor(protagonist, 1, starting_point)
	hero = _hero.visual
	_tower_health = CombatHealth.new()
	_tower_health.maximum = 100.0 * global_tower_hp_multiplier
	tower.add_child(_tower_health)
	_tower_health.depleted.connect(_tower_died)
	_tower_health.changed.connect(_hero_health_changed)
	_tower_target.receiver = _tower_health
	_tower_target.invulnerable = false
	_update_hud()


func _create_actor(definition: HeroConfig, rank: int, point: Vector2,
		hp_override := 0.0, power_override := 0.0) -> BattleHero:
	var actor := BattleHero.new()
	actor.mastery_levels = _mastery_for(definition)
	actor.bestiary_attack_bonus = 0.0 if definition == Skeleton else bestiary_hero_attack_bonus
	actor.allies = _actors
	actor.can_summon = _can_summon
	actor.position = point
	$Actors.add_child(actor)
	var regeneration := 0.0 if definition == Skeleton else _base_hero_regeneration()
	actor.setup(definition, rank, regeneration, enemies, effects, BattleBounds, hp_override, power_override)
	actor.departed.connect(_actor_departed)
	actor.summon_requested.connect(_summon)
	actor.projectile_requested.connect(_add_hero_projectile)
	actor.health.changed.connect(_hero_health_changed)
	_actors.append(actor)
	return actor


func _mastery_for(_definition: HeroConfig) -> Dictionary:
	return {}


func _actor_departed(actor: BattleHero) -> void:
	_actors.erase(actor)
	if _dragging_hero == actor:
		_dragging_hero = null
	if actor.config == Skeleton:
		actor.queue_free()


func _add_hero_projectile(shot: CombatProjectile, origin: Vector2) -> void:
	projectiles.add_child(shot)
	shot.global_position = origin
	_shots.append(shot)


func _can_summon(summoner: BattleHero, action: HeroSkill) -> bool:
	var existing := 0
	for actor in _actors:
		if actor.config == Skeleton:
			existing += 1
	if existing >= action.limit:
		return false
	for offset in [Vector2(-26, 16), Vector2(26, 16), Vector2(0, -30), Vector2(0, 30)]:
		var point: Vector2 = summoner.position + offset
		if BattleBounds.has_point(point) and enemies.is_spawn_clear(point):
			return true
	return false


func _summon(summoner: BattleHero, action: HeroSkill) -> void:
	if summoner.config.id != &"necromancer" or action.action != HeroSkill.Action.SUMMON \
			or not summoner.health.is_alive():
		return
	var existing := 0
	for actor in _actors:
		if actor.config == Skeleton:
			existing += 1
	for offset in [Vector2(-26, 16), Vector2(26, 16), Vector2(0, -30), Vector2(0, 30)]:
		if existing >= action.limit:
			break
		var point: Vector2 = summoner.position + offset
		if not BattleBounds.has_point(point) or not enemies.is_spawn_clear(point):
			continue
		var skeleton := _create_actor(Skeleton, 1, point,
			summoner.health.maximum * action.magnitude, summoner.power * action.damage)
		skeleton.lifetime = action.duration
		for effect in action.effects:
			summoner.play_effect(effect, point)
		existing += 1


func _start_studio_validation() -> void:
	var suite: Node = load("res://tests/combat_smoke.gd").new()
	add_child.call_deferred(suite)


func _base_hero_regeneration() -> float:
	return 0.0


func _tick_preview(_delta: float) -> void:
	pass


func _physics_process(delta: float) -> void:
	super(delta)
	if _area_left > 0.0:
		_area_left = maxf(0.0, _area_left - delta)
		queue_redraw()
	if _finished:
		return
	_tower_cooldown = maxf(0.0, _tower_cooldown - delta)
	if _tower_cooldown <= 0.0:
		_tower_attack()
	for index in range(_actors.size() - 1, -1, -1):
		_actors[index].advance(delta)


func _hero_hover_allowed() -> bool:
	return not _finished


func _process(_delta: float) -> void:
	if not _hero_hover_allowed() or not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		_dragging_hero = null
	var hovered: BattleHero
	if _hero_hover_allowed() and get_viewport().gui_get_hovered_control() == null:
		hovered = _dragging_hero if is_instance_valid(_dragging_hero) else _hero_at(get_global_mouse_position())
	if hovered != _hovered_hero:
		if is_instance_valid(_hovered_hero):
			_hovered_hero.set_hover_feedback(false)
		_hovered_hero = hovered
		if is_instance_valid(_hovered_hero):
			_hovered_hero.set_hover_feedback(true)
	var active := is_instance_valid(_hovered_hero)
	if active != _hero_cursor_active:
		_hero_cursor_active = active
		Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if active else Input.CURSOR_ARROW)


func _exit_tree() -> void:
	if _hero_cursor_active:
		Input.set_default_cursor_shape(Input.CURSOR_ARROW)


func _unhandled_input(event: InputEvent) -> void:
	if _finished or not event is InputEventMouseButton or event.button_index != MOUSE_BUTTON_LEFT:
		return
	var point := get_global_mouse_position()
	if event.pressed:
		_dragging_hero = _hero_at(point) if _hero_hover_allowed() else null
		_hero_press_ms = Time.get_ticks_msec()
		_hero_press_screen = event.position
	else:
		if is_instance_valid(_dragging_hero) and _hero_hover_allowed() \
				and Time.get_ticks_msec() - _hero_press_ms >= HeroDragHoldMs \
				and event.position.distance_squared_to(_hero_press_screen) >= HeroDragMinPixels * HeroDragMinPixels:
			_dragging_hero.reposition(point)
		_dragging_hero = null


func _hero_at(point: Vector2) -> BattleHero:
	var selected: BattleHero = null
	for actor in _actors:
		if actor.config != Skeleton and actor.contains_sprite(point) \
				and (selected == null or actor.position.y > selected.position.y):
			selected = actor
	return selected


func _try_reposition(point: Vector2) -> bool:
	return _hero.reposition(point)


func _tower_attack() -> void:
	var target := CombatTarget.closest(enemies.live_targets(), tower.position, tower.position, 215.0)
	if target == null:
		return
	var shot := CombatProjectile.new()
	shot.target = target
	shot.damage = 2.0 * global_tower_attack_multiplier
	shot.speed = 300.0
	projectiles.add_child(shot)
	shot.global_position = tower.position + Vector2(0, -77)
	_shots.append(shot)
	_tower_cooldown = 1.1


func _hero_health_changed(_current: float, _maximum: float) -> void:
	_update_hud()


func _tower_died() -> void:
	_end_battle()
	tower.set_deferred("collision_layer", 0)
	$Actors/Tower/Sprite2D.texture = preload("res://assets/runtime/tower/tower_destroyed.png")
	_update_hud()


func _end_battle() -> void:
	_finished = true
	enemies.running = false
	for shot in _shots:
		shot.cancel()


func _update_hud() -> void:
	_displayed_hits = enemies.hits_caused
	if _hero == null or _tower_health == null:
		return
	counters.text = tr("COMBAT_STATUS") % [ceili(_hero.health.current), ceili(_tower_health.current), enemies.deaths]
	if _finished:
		counters.text += " · " + tr("COMBAT_DEFEAT")
	elif enemies.count() == 0:
		counters.text += " · " + tr("COMBAT_VICTORY")


func _restart() -> void:
	get_tree().reload_current_scene()


func _draw() -> void:
	if _area_left > 0.0:
		var points := _area.outline()
		if points.size() > 2:
			draw_colored_polygon(points, Color(0.92, 0.75, 0.44, 0.35))
