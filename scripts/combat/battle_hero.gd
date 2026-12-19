class_name BattleHero
extends CharacterBody2D

signal departed(actor: BattleHero)
signal summon_requested(actor: BattleHero, action: HeroSkill)

const Recovery := 0.5
const BodyRadius := 7.0
const KnightReach := 52.0
const Group := preload("res://scripts/combat/lightweight_enemy_group.gd")

var mastery_levels: Dictionary = {}
var bestiary_attack_bonus := 0.0
var config: HeroConfig
var level: int
var visual: HeroAnimationPlayer
var health: CombatHealth
var bars: HeroCombatBars
var ally_target: LightweightEnemyTarget
var basic_left: float
var skill_left: float
var recovery_left: float
var basic_hits: int
var skill_hits: int
var power: float
var lifetime := -1.0
var _group: Group
var _effects: DeathEffects
var _bounds: Rect2
var _base_hp: float
var _base_power: float
var _speed: float
var _regeneration: float
var _basic: HeroSkill
var _skill: HeroSkill
var _action: HeroSkill
var _target: CombatTarget
var _direction := Vector2.RIGHT
var _windup: float
var _guard_left: float
var _channel_left: float
var _pulse: SkillStatus
var _pulse_area: HeroActionArea
var _pulse_limit: int
var _area: HeroActionArea
var _area_left: float
var _frames := {}


func setup(definition: HeroConfig, rank: int, regeneration: float, group: Group,
		effects: DeathEffects, bounds: Rect2, hp_override := 0.0, power_override := 0.0) -> void:
	config = definition
	_group = group
	_effects = effects
	_bounds = bounds
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	collision_layer = 1
	collision_mask = 6
	var shape := CircleShape2D.new()
	shape.radius = BodyRadius
	var footprint := CollisionShape2D.new()
	footprint.shape = shape
	add_child(footprint)
	_basic = HeroSkill.basic_for_class(config.id)
	_skill = HeroSkill.for_class(config.id)
	var baseline_hp: float = config.base_max_hp if config.base_max_hp > 0.0 \
		else float(HeroConfig.TIER_HP[config.tier - 1] + config.hp_points)
	_base_hp = hp_override if hp_override > 0.0 else baseline_hp
	_base_power = power_override if power_override > 0.0 \
		else float(HeroConfig.TIER_ATK[config.tier - 1] + config.attack_points)
	_speed = config.move_speed * (1.0 + config.move_speed_points * config.percent_per_point)
	_regeneration = regeneration
	visual = HeroAnimationPlayer.new()
	add_child(visual)
	visual.setup(config)
	health = CombatHealth.new()
	health.maximum = _resolve_level(rank)
	add_child(health)
	health.depleted.connect(_die)
	bars = HeroCombatBars.new()
	bars.setup(config, health, _skill.cooldown if _skill else 0.0)
	add_child(bars)
	ally_target = LightweightEnemyTarget.new(global_position, BodyRadius, ceili(health.maximum), false)
	ally_target.receiver = health
	_group.register_target(ally_target)


func _resolve_level(rank: int) -> float:
	level = rank
	var values: Dictionary[StringName, float] = {
		&"ATTRIBUTE.max_hp": _base_hp, &"ATTRIBUTE.attack_damage": _base_power,
		&"ATTRIBUTE.move_speed": _speed, &"ATTRIBUTE.hp_regeneration": _regeneration,
	}
	var modifiers: Array[AttributeResolver.Modifier] = [
		AttributeResolver.Modifier.new(&"run_level_hp", AttributeResolver.Scope.ATTRIBUTE,
			&"max_hp", AttributeResolver.Operation.MULTIPLY, 1.0 + 0.20 * (rank - 1)),
		AttributeResolver.Modifier.new(&"run_level_attack", AttributeResolver.Scope.ATTRIBUTE,
			&"attack_damage", AttributeResolver.Operation.MULTIPLY, 1.0 + 0.15 * (rank - 1)),
	]
	modifiers.append(AttributeResolver.Modifier.new(&"mastery_hp", AttributeResolver.Scope.ATTRIBUTE,
		&"max_hp", AttributeResolver.Operation.MULTIPLY, 1.0 + 0.04 * int(mastery_levels.get("vitality", 0))))
	modifiers.append(AttributeResolver.Modifier.new(&"mastery_attack", AttributeResolver.Scope.ATTRIBUTE,
		&"attack_damage", AttributeResolver.Operation.MULTIPLY, 1.0 + 0.02 * int(mastery_levels.get("attack", 0))))
	modifiers.append(AttributeResolver.Modifier.new(&"bestiary_attack", AttributeResolver.Scope.ATTRIBUTE,
		&"attack_damage", AttributeResolver.Operation.MULTIPLY, 1.0 + bestiary_attack_bonus))
	var resolved := AttributeResolver.resolve(AttributeResolver.Reference.new(values), modifiers)
	power = resolved.value(AttributeResolver.Scope.ATTRIBUTE, &"attack_damage")
	_regeneration = resolved.value(AttributeResolver.Scope.ATTRIBUTE, &"hp_regeneration")
	_speed = resolved.value(AttributeResolver.Scope.ATTRIBUTE, &"move_speed")
	return resolved.value(AttributeResolver.Scope.ATTRIBUTE, &"max_hp")


func upgrade(rank: int) -> void:
	health.resize_preserving_loss(_resolve_level(rank))
	ally_target.max_hp = ceili(health.maximum)
	ally_target.hp = health.current


func regenerate(delta: float) -> void:
	health.heal(_regeneration * delta, 0, false)


func contains_sprite(point: Vector2) -> bool:
	return visual.get_rect().has_point(visual.to_local(point))


func advance(delta: float) -> void:
	if not health.is_alive():
		return
	if lifetime >= 0.0:
		lifetime = maxf(0.0, lifetime - delta)
		if lifetime <= 0.0:
			health.take_damage(health.maximum)
			return
	visual.tick(delta, false)
	if _guard_left > 0.0:
		_guard_left = maxf(0.0, _guard_left - delta)
		if _guard_left <= 0.0:
			health.guardian_reduction = 0.0
	_advance_pulse(delta)
	if _area_left > 0.0:
		_area_left = maxf(0.0, _area_left - delta)
		queue_redraw()
	basic_left = maxf(0.0, basic_left - delta)
	skill_left = maxf(0.0, skill_left - delta)
	bars.set_remaining(skill_left)
	recovery_left = maxf(0.0, recovery_left - delta)
	if _action != null:
		_windup -= delta
		if _windup <= 0.000001:
			_resolve_action()
		return
	_channel_left = maxf(0.0, _channel_left - delta)
	if recovery_left > 0.0 or _channel_left > 0.0:
		return
	if not is_instance_valid(_target) or not _target.is_targetable() \
			or not _target.within_reach(global_position, config.detection_radius):
		_target = CombatTarget.closest(_group.live_targets(), global_position, global_position, config.detection_radius)
	if _target == null:
		visual.advance_locomotion(0.0, _speed, false)
		return
	var offset := _target.global_position - global_position
	var basic_reach := _reach(_basic)
	if _skill != null and skill_left <= 0.0 and offset.length_squared() <= _reach(_skill) ** 2:
		skill_left = _skill.cooldown
		bars.set_remaining(skill_left)
		_begin_action(_skill, offset)
	elif basic_left <= 0.0 and offset.length_squared() <= basic_reach * basic_reach:
		basic_left = config.attack_interval
		_begin_action(_basic, offset)
	elif offset.length_squared() > basic_reach * basic_reach:
		_move(_target.global_position, delta)
	else:
		visual.advance_locomotion(0.0, _speed, false)


func _reach(action: HeroSkill) -> float:
	var baseline := KnightReach if config.id == &"knight" else config.attack_reach
	return config.detection_radius if action.action == HeroSkill.Action.SUMMON \
		else action.attack_reach_for(baseline, config.attack_reach)


func _move(destination: Vector2, delta: float) -> void:
	var origin := global_position
	var step := origin.move_toward(destination.clamp(_bounds.position, _bounds.end), _speed * delta)
	move_and_collide(step - origin)
	var travel := global_position - origin
	if absf(travel.x) > 0.01:
		visual.flip_h = travel.x < 0.0
	visual.advance_locomotion(travel.length(), _speed, false)
	ally_target.position = global_position


func reposition(point: Vector2) -> bool:
	if not health.is_alive() or not _bounds.has_point(point) or not _group.is_spawn_clear(point):
		return false
	_action = null
	_pulse = null
	_channel_left = 0.0
	_target = null
	visual.stop_timed_action()
	global_position = point
	ally_target.position = point
	recovery_left = Recovery
	return true


func _begin_action(action: HeroSkill, offset: Vector2) -> void:
	_action = action
	_direction = offset.normalized() if offset.length_squared() > 0.0 else _direction
	if absf(_direction.x) > 0.01:
		visual.flip_h = _direction.x < 0.0
	var animation := config.animation
	var fps := action.animation_fps if action.animation_fps > 0.0 else animation.skill_fps
	var frame := animation.skill_apply_frame if action == _skill else animation.basic_frame
	if not action.hit_frames.is_empty():
		frame = action.hit_frames[0]
	_windup = maxf(0.0, (frame - action.animation_first_frame) / fps)
	var duration := action.execution_duration if action.execution_duration > 0.0 \
		else (5 - action.animation_first_frame) / fps
	visual.play_timed_action(true, fps, duration, false, action.hold_last_frame, action.animation_first_frame)


func _resolve_action() -> void:
	var action := _action
	_action = null
	if action.action == HeroSkill.Action.SUMMON:
		if config.id == &"necromancer":
			summon_requested.emit(self, action)
		return
	var center := global_position
	var target_point := center
	if is_instance_valid(_target) and _target.is_targetable():
		target_point = _target.global_position
	if action.action == HeroSkill.Action.TARGET_AREA:
		if center.distance_squared_to(target_point) > _reach(action) ** 2:
			return
		center = target_point
	_area = HeroActionArea.from_skill(action, center, _direction, _reach(action))
	if _area.shape == HeroSkill.Action.LINE:
		_area.size.y += action.area_width_bonus
	if action.action == HeroSkill.Action.SINGLE:
		_area.shape = HeroSkill.Action.CONE
		_area.angle = deg_to_rad(55.0)
		_area.radius = _reach(action)
	var targets := _area.targets(_group.live_targets(), 0 if action == _basic else action.limit)
	for enemy in targets:
		enemy.receive_damage(power * action.damage * action.initial_damage_scale)
	if action == _basic:
		basic_hits += targets.size()
	else:
		skill_hits += targets.size()
		if action.damage_reduction > 0.0:
			health.guardian_reduction = action.damage_reduction
			_guard_left = action.duration
		if action.pulse_attack_scale > 0.0 and action.hits > 0 and action.tick_interval > 0.0:
			_pulse = SkillStatus.new(action.duration, 0)
			_pulse.ticks = action.hits
			_pulse.interval = action.tick_interval
			_pulse.next_tick = action.tick_interval
			_pulse.tick_damage = power * action.damage * action.pulse_attack_scale
			_pulse_area = _area
			_pulse_limit = action.limit
			_channel_left = action.execution_duration
	for effect in action.effects:
		if effect.event == HeroActionEffect.Event.APPLY or effect.event == HeroActionEffect.Event.IMPACT:
			play_effect(effect, target_point if effect.origin == HeroActionEffect.Origin.TARGET else global_position)
	_area_left = 0.16
	queue_redraw()


func _advance_pulse(delta: float) -> void:
	if _pulse == null:
		return
	_pulse.next_tick -= delta
	if _pulse.next_tick <= 0.000001:
		var targets := _pulse_area.targets(_group.live_targets(), _pulse_limit)
		for enemy in targets:
			enemy.receive_damage(_pulse.tick_damage)
		skill_hits += targets.size()
		_pulse.next_tick += _pulse.interval
		_pulse.ticks -= 1
		if _pulse.ticks == 0:
			_pulse = null


func play_effect(spec: HeroActionEffect, point: Vector2) -> void:
	if spec.texture == null or spec.frame_size.x < 1 or spec.frame_size.y < 1:
		return
	if not _frames.has(spec):
		var frames := SpriteFrames.new()
		frames.set_animation_loop(&"default", false)
		frames.set_animation_speed(&"default", spec.fps)
		var columns := spec.texture.get_width() / float(spec.frame_size.x)
		for index in spec.frame_count:
			var frame := AtlasTexture.new()
			frame.atlas = spec.texture
			var row := floori(index / columns)
			frame.region = Rect2(Vector2i(index % int(columns), row) * spec.frame_size, spec.frame_size)
			frames.add_frame(&"default", frame)
		_frames[spec] = frames
	var effect := AnimatedSprite2D.new()
	effect.sprite_frames = _frames[spec]
	effect.scale = spec.scale
	effect.rotation = _direction.angle() if spec.aim else 0.0
	effect.z_index = spec.z_index
	get_parent().add_child(effect)
	effect.global_position = point + Vector2(spec.offset.x, 0).rotated(_direction.angle()) + Vector2(0, spec.offset.y)
	effect.animation_finished.connect(effect.queue_free)
	effect.play()


func _die() -> void:
	_group.unregister_target(ally_target)
	set_deferred("collision_layer", 0)
	set_deferred("collision_mask", 0)
	_action = null
	visual.show_faint()
	_effects.play_hero(visual, null, config.animation.faint_hold)
	hide()
	departed.emit(self)


func _draw() -> void:
	if _area_left > 0.0:
		var points := _area.outline()
		for index in points.size():
			points[index] = to_local(points[index])
		if points.size() > 2:
			draw_colored_polygon(points, Color(0.92, 0.75, 0.44, 0.35))
