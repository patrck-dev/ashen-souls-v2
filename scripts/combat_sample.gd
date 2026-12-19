extends "res://scripts/foundation.gd"
## Amostra de combate da V2-01 com a classe Knight.

const BasicReach := 52.0
const Recovery := 0.5
const BattleBounds := Rect2(100, 120, 1080, 550)

var _hero_body: CharacterBody2D
var _hero_health: CombatHealth
var _hero_bars: HeroCombatBars
var _tower_health: CombatHealth
var _hero_target: LightweightEnemyTarget
var _basic: HeroSkill
var _skill: HeroSkill
var _basic_left: float
var _skill_left: float
var _windup: float
var _action: HeroSkill
var _direction := Vector2.RIGHT
var _recovery: float
var _dragging := false
var _target: CombatTarget
var _area: HeroActionArea
var _area_left: float
var _finished := false
var _basic_hits: int
var _skill_hits: int
var _hero_speed: float
var _hero_damage: float
var _tower_cooldown: float
var _skill_frames: SpriteFrames
var _hero_profile: AttributeResolver.Resolution


func _ready() -> void:
	super()
	$HUD/Panel/Row/Title.text = "COMBAT_TITLE"
	spawn_button.text = "COMBAT_RESTART"
	spawn_button.pressed.disconnect(spawn_group)
	spawn_button.pressed.connect(_restart)
	defeat_button.hide()
	_basic = HeroSkill.basic_for_class(Knight.id)
	_skill = HeroSkill.for_class(Knight.id)
	_skill_frames = _prepare_effect(_skill.effects[0])
	var values: Dictionary[StringName, float] = {
		&"ATTRIBUTE.max_hp": Knight.base_max_hp,
		&"ATTRIBUTE.attack_damage": HeroConfig.TIER_ATK[Knight.tier - 1] + Knight.attack_points,
		&"ATTRIBUTE.move_speed": Knight.move_speed * (1.0 + Knight.move_speed_points * Knight.percent_per_point),
		&"ATTRIBUTE.hp_regeneration": _base_hero_regeneration(),
	}
	_hero_profile = AttributeResolver.resolve(AttributeResolver.Reference.new(values), [])
	_hero_speed = _hero_profile.value(AttributeResolver.Scope.ATTRIBUTE, &"move_speed")
	_hero_damage = _hero_profile.value(AttributeResolver.Scope.ATTRIBUTE, &"attack_damage")
	_hero_body = CharacterBody2D.new()
	_hero_body.motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	_hero_body.collision_layer = 1
	_hero_body.collision_mask = 6
	_hero_body.position = hero.position
	var shape := CircleShape2D.new()
	shape.radius = 7.0
	var footprint := CollisionShape2D.new()
	footprint.shape = shape
	_hero_body.add_child(footprint)
	$Actors.add_child(_hero_body)
	hero.reparent(_hero_body)
	hero.position = Vector2.ZERO
	_hero_health = _new_health(_hero_body, _hero_profile.value(AttributeResolver.Scope.ATTRIBUTE, &"max_hp"))
	_hero_bars = HeroCombatBars.new()
	_hero_bars.setup(Knight, _hero_health, _skill.cooldown)
	_hero_body.add_child(_hero_bars)
	_hero_health.depleted.connect(_hero_died)
	_hero_health.changed.connect(_hero_health_changed)
	_hero_target = LightweightEnemyTarget.new(_hero_body.position, 7.0, int(_hero_health.maximum), false)
	_hero_target.receiver = _hero_health
	enemies.register_target(_hero_target)
	_tower_health = _new_health(tower, 100.0)
	_tower_health.depleted.connect(_tower_died)
	_tower_health.changed.connect(_hero_health_changed)
	_tower_target.receiver = _tower_health
	_tower_target.invulnerable = false
	_update_hud()


func _start_studio_validation() -> void:
	var suite: Node = load("res://tests/combat_smoke.gd").new()
	add_child.call_deferred(suite)


func _base_hero_regeneration() -> float:
	return 0.0


func _new_health(actor: Node2D, maximum: float) -> CombatHealth:
	var health := CombatHealth.new()
	health.maximum = maximum
	actor.add_child(health)
	return health


func _prepare_effect(effect: HeroActionEffect) -> SpriteFrames:
	var frames := SpriteFrames.new()
	frames.set_animation_loop(&"default", false)
	frames.set_animation_speed(&"default", effect.fps)
	var columns := int(float(effect.texture.get_width()) / effect.frame_size.x)
	for index in effect.frame_count:
		var frame := AtlasTexture.new()
		frame.atlas = effect.texture
		var row := floori(float(index) / columns)
		frame.region = Rect2(Vector2i(index % columns, row) * effect.frame_size, effect.frame_size)
		frames.add_frame(&"default", frame)
	return frames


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
	if not _hero_health.is_alive():
		return
	_basic_left = maxf(0.0, _basic_left - delta)
	_skill_left = maxf(0.0, _skill_left - delta)
	_hero_bars.set_remaining(_skill_left)
	_recovery = maxf(0.0, _recovery - delta)
	if _action != null:
		_windup -= delta
		if _windup <= 0.000001:
			_resolve_action()
		return
	var origin := _hero_body.global_position
	if _recovery > 0.0:
		return
	if not is_instance_valid(_target) or not _target.is_targetable() \
			or not _target.within_reach(origin, Knight.detection_radius):
		_target = CombatTarget.closest(enemies.live_targets(), origin, origin, Knight.detection_radius)
	if _target == null:
		hero.advance_locomotion(0.0, _hero_speed, false)
		return
	var offset := _target.global_position - origin
	var skill_reach := _skill.attack_reach_for(BasicReach, Knight.attack_reach)
	if _skill_left <= 0.0 and offset.length_squared() <= skill_reach * skill_reach:
		_skill_left = _skill.cooldown
		_hero_bars.set_remaining(_skill_left)
		_begin_action(_skill, offset, true)
	elif _basic_left <= 0.0 and offset.length_squared() <= BasicReach * BasicReach:
		_basic_left = Knight.attack_interval
		_begin_action(_basic, offset, false)
	elif offset.length_squared() > BasicReach * BasicReach:
		_move(origin, _target.global_position, delta)
	else:
		hero.advance_locomotion(0.0, _hero_speed, false)


func _move(origin: Vector2, destination: Vector2, delta: float) -> void:
	var step := origin.move_toward(destination.clamp(BattleBounds.position, BattleBounds.end), _hero_speed * delta)
	_hero_body.move_and_collide(step - origin)
	var travel := _hero_body.global_position - origin
	if absf(travel.x) > 0.01:
		hero.flip_h = travel.x < 0.0
	hero.advance_locomotion(travel.length(), _hero_speed, false)
	_hero_target.position = _hero_body.global_position


func _begin_action(action: HeroSkill, offset: Vector2, special: bool) -> void:
	_action = action
	_direction = offset.normalized() if offset.length_squared() > 0.0 else _direction
	if absf(_direction.x) > 0.01:
		hero.flip_h = _direction.x < 0.0
	var animation := Knight.animation
	var fps := action.animation_fps if action.animation_fps > 0.0 else animation.skill_fps
	var hit_frame := animation.skill_apply_frame if special else action.hit_frames[0]
	_windup = (hit_frame - action.animation_first_frame) / fps
	var duration := (5 - action.animation_first_frame) / fps
	hero.play_timed_action(true, fps, duration, false, false, action.animation_first_frame)


func _resolve_action() -> void:
	var origin := _hero_body.global_position
	var is_basic := _action == _basic
	var reach := BasicReach if is_basic else _action.attack_reach_for(BasicReach, Knight.attack_reach)
	_area = HeroActionArea.from_skill(_action, origin, _direction, reach)
	if is_basic:
		_area.shape = HeroSkill.Action.CONE
		_area.angle = deg_to_rad(55.0)
		_area.radius = BasicReach
	var targets := _area.targets(enemies.live_targets(), 0 if is_basic else _action.limit)
	for enemy in targets:
		enemy.receive_damage(_hero_damage * _action.damage)
	if is_basic:
		_basic_hits += targets.size()
	else:
		_skill_hits += targets.size()
		var spec := _skill.effects[0]
		var effect := AnimatedSprite2D.new()
		effect.sprite_frames = _skill_frames
		effect.scale = spec.scale
		effect.rotation = _direction.angle() if spec.aim else 0.0
		effect.position = origin + Vector2(spec.offset.x, 0).rotated(_direction.angle()) + Vector2(0, spec.offset.y)
		effect.z_index = spec.z_index
		$Actors.add_child(effect)
		effect.animation_finished.connect(effect.queue_free)
		effect.play()
	_area_left = 0.16
	_action = null
	queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if not event is InputEventMouseButton or event.button_index != MOUSE_BUTTON_LEFT:
		return
	if _finished or not _hero_health.is_alive():
		return
	var point := get_global_mouse_position()
	if event.pressed:
		_dragging = hero.get_rect().has_point(hero.to_local(point))
	elif _dragging:
		_dragging = false
		_try_reposition(point)


func _try_reposition(point: Vector2) -> bool:
	if not BattleBounds.has_point(point) or not enemies.is_spawn_clear(point):
		return false
	_action = null
	_target = null
	hero.stop_timed_action()
	_hero_body.global_position = point
	_hero_target.position = point
	_recovery = Recovery
	return true


func _tower_attack() -> void:
	var target := CombatTarget.closest(enemies.live_targets(), tower.position, tower.position, 215.0)
	if target == null:
		return
	var shot := CombatProjectile.new()
	shot.target = target
	shot.damage = 2.0
	shot.speed = 300.0
	projectiles.add_child(shot)
	shot.global_position = tower.position + Vector2(0, -77)
	_shots.append(shot)
	_tower_cooldown = 1.1


func _hero_health_changed(_current: float, _maximum: float) -> void:
	_update_hud()


func _hero_died() -> void:
	enemies.unregister_target(_hero_target)
	_hero_body.set_deferred("collision_layer", 0)
	_hero_body.set_deferred("collision_mask", 0)
	_action = null
	hero.show_faint()
	effects.play_hero(hero, null, Knight.animation.faint_hold)
	hero.hide()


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
	if _hero_health == null or _tower_health == null:
		return
	counters.text = tr("COMBAT_STATUS") % [ceili(_hero_health.current), ceili(_tower_health.current), enemies.deaths]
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
