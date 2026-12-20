class_name BattleHero
extends CharacterBody2D

signal departed(actor: BattleHero)
signal summon_requested(actor: BattleHero, action: HeroSkill)
signal projectile_requested(shot: CombatProjectile, origin: Vector2)

enum TestMode { BOTH, BASIC, PRIMARY, MANUAL }
const SUPPORT := [HeroSkill.Action.HEAL, HeroSkill.Action.ANTHEM, HeroSkill.Action.JUDGMENT]

class Pulse:
	var area: HeroActionArea
	var action: HeroSkill
	var power: float
	var left: int
	var duration: float
	var elapsed: float
	var next_hit: float
	var first := false

const Recovery := 0.5
const BodyRadius := 7.0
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
var test_mode := TestMode.BOTH
var allies: Array[BattleHero] = []
var can_summon: Callable
var applications: int
var _resolved: AttributeResolver.Resolution
var _blessing: SkillStatus
var _anthem: SkillStatus
var _shield_left: float
var _hit_frames: PackedInt32Array
var _hit_index: int
var _windup_fps: float
var _locked_point: Vector2
var _cue_generation: int
var lifetime := -1.0
var field_summon := false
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
var _defending_tower := false
var _hover_feedback := false
var _direction := Vector2.RIGHT
var _windup: float
var _guard_left: float
var _channel_left: float
var _pulses: Array[Pulse] = []
var _area: HeroActionArea
var _area_left: float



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
	_speed = config.move_speed * 1.25 * (1.0 + config.move_speed_points * config.percent_per_point)
	_regeneration = regeneration
	visual = HeroAnimationPlayer.new()
	add_child(visual)
	visual.setup(config)
	health = CombatHealth.new()
	health.maximum = _resolve_level(rank)
	add_child(health)
	health.depleted.connect(_die)
	bars = HeroCombatBars.new()
	bars.setup(config, health, effective_primary_interval())
	add_child(bars)
	ally_target = LightweightEnemyTarget.new(global_position, BodyRadius, ceili(health.maximum), false)
	ally_target.receiver = health
	_group.register_target(ally_target)


func _resolve_level(rank: int) -> float:
	level = rank
	var values: Dictionary[StringName, float] = {
		&"ATTRIBUTE.max_hp": _base_hp, &"ATTRIBUTE.attack_damage": _base_power,
		&"ATTRIBUTE.move_speed": _speed, &"ATTRIBUTE.hp_regeneration": _regeneration,
		&"ATTRIBUTE.attack_interval": config.attack_interval,
		&"SKILL.cooldown": _skill.cooldown if _skill != null else 0.0,
		&"SKILL.power": 1.0,
		&"BASIC.range_multiplier": 1.0,
		&"ATTRIBUTE.attack_reach": config.combat_reach_override if config.combat_reach_override > 0.0 else config.attack_reach,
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
	modifiers.append(AttributeResolver.Modifier.new(&"mastery_speed", AttributeResolver.Scope.ATTRIBUTE,
		&"attack_interval", AttributeResolver.Operation.FREQUENCY, 0.02 * int(mastery_levels.get("attack_speed", 0))))
	modifiers.append(AttributeResolver.Modifier.new(&"mastery_recovery", AttributeResolver.Scope.SKILL,
		&"cooldown", AttributeResolver.Operation.MULTIPLY, 1.0 - 0.02 * int(mastery_levels.get("skill_recovery", 0))))
	modifiers.append(AttributeResolver.Modifier.new(&"mastery_range", AttributeResolver.Scope.BASIC,
		&"range_multiplier", AttributeResolver.Operation.MULTIPLY, 1.0 + 0.01 * int(mastery_levels.get("attack_range", 0))))
	modifiers.append(AttributeResolver.Modifier.new(&"mastery_skill_power", AttributeResolver.Scope.SKILL,
		&"power", AttributeResolver.Operation.MULTIPLY, 1.0 + 0.03 * int(mastery_levels.get("skill_power", 0))))
	_resolved = AttributeResolver.resolve(AttributeResolver.Reference.new(values), modifiers)
	power = _resolved.value(AttributeResolver.Scope.ATTRIBUTE, &"attack_damage")
	_regeneration = _resolved.value(AttributeResolver.Scope.ATTRIBUTE, &"hp_regeneration")
	_speed = _resolved.value(AttributeResolver.Scope.ATTRIBUTE, &"move_speed")
	return _resolved.value(AttributeResolver.Scope.ATTRIBUTE, &"max_hp")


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
			if field_summon:
				expire_field_summon()
			else:
				health.take_damage(health.maximum)
			return
	visual.tick(delta, false)
	if _guard_left > 0.0:
		_guard_left = maxf(0.0, _guard_left - delta)
		if _guard_left <= 0.0:
			health.guardian_reduction = 0.0
	_advance_statuses(delta)
	_advance_pulses(delta)
	if _area_left > 0.0:
		_area_left = maxf(0.0, _area_left - delta)
		queue_redraw()
	basic_left = maxf(0.0, basic_left - delta)
	skill_left = maxf(0.0, skill_left - delta)
	bars.set_remaining(skill_left)
	recovery_left = maxf(0.0, recovery_left - delta)
	if _action != null:
		_windup -= delta
		while _action != null and _windup <= 0.000001:
			_resolve_hit()
		return
	_channel_left = maxf(0.0, _channel_left - delta)
	if recovery_left > 0.0 or _channel_left > 0.0 or test_mode == TestMode.MANUAL:
		return
	var allow_primary := test_mode != TestMode.BASIC
	var allow_basic := test_mode != TestMode.PRIMARY
	_refresh_target()
	if allow_primary and _try_action(_skill):
		return
	if allow_basic and _try_action(_basic):
		return
	if _target != null:
		var reach := _reach(_basic) if allow_basic else (_reach(_skill) if _skill != null else 0.0)
		if global_position.distance_squared_to(_target.global_position) > reach * reach:
			_move(_target.global_position, delta)
			return
	visual.advance_locomotion(0.0, _speed, false)


func request_action(primary: bool) -> bool:
	if not health.is_alive() or _action != null or _channel_left > 0.0 or recovery_left > 0.0:
		return false
	_refresh_target()
	return _try_action(_skill if primary else _basic)


func _refresh_target() -> void:
	if is_instance_valid(_target) and _target.is_targetable():
		if _defending_tower or _target.within_reach(global_position, config.detection_radius):
			return
	_defending_tower = false
	_target = CombatTarget.closest(_group.live_targets(), global_position, global_position, config.detection_radius)
	if _target == null:
		_target = _group.tower_threat(global_position)
		_defending_tower = _target != null


func _try_action(action: HeroSkill) -> bool:
	if action == null:
		return false
	var primary := action == _skill
	if (skill_left if primary else basic_left) > 0.0:
		return false
	var offset := Vector2.ZERO
	if action.action == HeroSkill.Action.SUMMON:
		if config.id != &"necromancer" or not can_summon.is_valid() or not can_summon.call(self, action):
			return false
	elif action.action not in SUPPORT:
		if _target == null:
			return false
		offset = _target.global_position - global_position
		if offset.length_squared() > _reach(action) ** 2:
			return false
	if primary:
		skill_left = effective_primary_interval()
		bars.set_remaining(skill_left)
	else:
		basic_left = effective_basic_interval()
	_begin_action(action, offset)
	return true


func effective_basic_interval() -> float:
	var frequency := 1.0 + (_anthem.magnitude if _anthem != null else 0.0)
	if health.field_card_status != null:
		frequency *= 1.0 + health.field_card_status.attack_speed_bonus
	return _resolved.value(AttributeResolver.Scope.ATTRIBUTE, &"attack_interval") / frequency


func effective_primary_interval() -> float:
	var interval := _resolved.value(AttributeResolver.Scope.SKILL, &"cooldown")
	if health.field_card_status != null:
		interval *= 1.0 - clampf(health.field_card_status.cooldown_reduction, 0.0, 1.0)
	return interval

func _skill_scale(action: HeroSkill) -> float:
	return _resolved.value(AttributeResolver.Scope.SKILL, &"power") if action == _skill else 1.0

func effective_power() -> float:
	var factor := 1.0 + (_blessing.magnitude if _blessing != null else 0.0)
	if health.field_card_status != null:
		factor *= 1.0 + health.field_card_status.attack_bonus
	return power * factor


func effective_stats() -> Dictionary:
	return {"hp": health.current, "max_hp": health.maximum, "attack": effective_power(),
		"speed": _speed, "detection": config.detection_radius, "regen": _regeneration,
		"basic_reach": _reach(_basic), "basic_interval": effective_basic_interval(),
		"primary_reach": _reach(_skill) if _skill != null else 0.0,
		"primary_interval": effective_primary_interval()}


func _reach(action: HeroSkill) -> float:
	var reach := config.detection_radius if action.action == HeroSkill.Action.SUMMON else action.attack_reach_for(
		_resolved.value(AttributeResolver.Scope.ATTRIBUTE, &"attack_reach"), config.attack_reach)
	return reach * (_resolved.value(AttributeResolver.Scope.BASIC, &"range_multiplier") if action == _basic else 1.0)


func _move(destination: Vector2, delta: float) -> void:
	var origin := global_position
	var step := origin.move_toward(destination.clamp(_bounds.position, _bounds.end), _speed * delta)
	var collision := move_and_collide(step - origin)
	if collision != null:
		var slide := collision.get_remainder().slide(collision.get_normal())
		if not slide.is_zero_approx():
			move_and_collide(slide)
	var travel := global_position - origin
	if absf(travel.x) > 0.01:
		visual.flip_h = travel.x < 0.0
	visual.advance_locomotion(travel.length(), _speed, false)
	ally_target.position = global_position


func reposition(point: Vector2) -> bool:
	if not health.is_alive() or not _bounds.has_point(point) or not _group.is_spawn_clear(point):
		return false
	_action = null
	_cancel_channel()
	_target = null
	_defending_tower = false
	visual.stop_timed_action()
	global_position = point
	ally_target.position = point
	recovery_left = Recovery
	return true


func _begin_action(action: HeroSkill, offset: Vector2) -> void:
	_action = action
	_locked_point = global_position + offset
	_direction = offset.normalized() if offset.length_squared() > 0.0 else _direction
	if absf(_direction.x) > 0.01:
		visual.flip_h = _direction.x < 0.0
	var animation := config.animation
	_windup_fps = action.animation_fps if action.animation_fps > 0.0 else animation.skill_fps
	var frame := animation.skill_apply_frame if action == _skill else animation.basic_frame
	_hit_frames = action.hit_frames if not action.hit_frames.is_empty() else PackedInt32Array([frame])
	_hit_index = 0
	_windup = maxf(0.0, (_hit_frames[0] - action.animation_first_frame) / _windup_fps)
	var duration := action.execution_duration if action.execution_duration > 0.0 \
		else (5 - action.animation_first_frame) / _windup_fps
	visual.play_timed_action(true, _windup_fps, duration, action.loop_animation,
		action.hold_last_frame, action.animation_first_frame)
	if action.action != HeroSkill.Action.SUMMON:
		_emit_effects(action, HeroActionEffect.Event.START, _locked_point, global_position)


func _resolve_hit() -> void:
	var action := _action
	var first := _hit_index == 0
	_hit_index += 1
	if _hit_index < _hit_frames.size():
		_windup += (_hit_frames[_hit_index] - _hit_frames[_hit_index - 1]) / _windup_fps
	else:
		_action = null
	applications += 1
	if action.action == HeroSkill.Action.SUMMON:
		summon_requested.emit(self, action)
		return
	var has_target := is_instance_valid(_target) and _target.is_targetable()
	var target_point := _target.global_position if has_target else _locked_point
	if action.action in [HeroSkill.Action.MISSILE, HeroSkill.Action.FLASK]:
		if (has_target and global_position.distance_squared_to(target_point) <= _reach(action) ** 2) \
				or (not has_target and action.action == HeroSkill.Action.FLASK):
			_launch(action, target_point)
		return
	if action.action == HeroSkill.Action.TARGET_AREA and not has_target:
		return
	if action.action == HeroSkill.Action.GRASP:
		target_point = _grasp_center(action, target_point)
	var area := _make_area(action, target_point)
	if first:
		_emit_effects(action, HeroActionEffect.Event.APPLY, target_point, area.origin)
		if action.hold_last_frame:
			visual.hold_action_frame()
	if action.action in SUPPORT:
		_apply_support(action, area)
		if action.action != HeroSkill.Action.JUDGMENT:
			return
	if action.damage_reduction > 0.0:
		health.guardian_reduction = minf(1.0, action.damage_reduction * _skill_scale(action))
		_guard_left = action.duration
	_apply_damage_area(action, area, effective_power(), first)


func _make_area(action: HeroSkill, point: Vector2, direction := Vector2.ZERO) -> HeroActionArea:
	var center := point if action.action in [HeroSkill.Action.TARGET_AREA, HeroSkill.Action.GRASP,
		HeroSkill.Action.FLASK, HeroSkill.Action.MISSILE] else global_position
	var area := HeroActionArea.from_skill(action, center, _direction if direction.is_zero_approx() else direction,
		_reach(action))
	if action == _basic:
		var factor := _resolved.value(AttributeResolver.Scope.BASIC, &"range_multiplier")
		if action.radius > 0.0 and action.action in [HeroSkill.Action.CIRCLE, HeroSkill.Action.CONE]:
			area.radius *= factor
		if action.action == HeroSkill.Action.LINE and action.area_size.x > 0.0:
			area.size.x *= factor
	area.radius += action.area_radius_bonus
	if area.shape == HeroSkill.Action.LINE:
		area.size.y += action.area_width_bonus
	if action.action in [HeroSkill.Action.SINGLE, HeroSkill.Action.TWIN]:
		area.shape = HeroSkill.Action.CONE
		area.angle = deg_to_rad(action.basic_cone_angle * 0.5)
		area.radius = _reach(action)
	return area


func preview_area(primary: bool, point: Vector2) -> HeroActionArea:
	var action := _skill if primary else _basic
	if action == null:
		return null
	var direction := _direction
	var offset := point - global_position
	if not offset.is_zero_approx():
		direction = offset.normalized()
	return _make_area(action, point, direction)


func _grasp_center(action: HeroSkill, fallback: Vector2) -> Vector2:
	var best := fallback
	var largest := 0
	var candidates := _group.live_targets()
	for candidate in candidates:
		if not candidate.is_targetable() or not candidate.within_reach(global_position, _reach(action)):
			continue
		var count := _make_area(action, candidate.global_position).count_targets(candidates, action.limit)
		if count > largest:
			best = candidate.global_position
			largest = count
			if action.limit > 0 and count >= action.limit:
				break
	return best


func _launch(action: HeroSkill, point: Vector2) -> void:
	var shot := CombatProjectile.new()
	shot.source = self
	shot.source_is_hero = true
	shot.source_active = health.is_alive
	shot.target = _target if is_instance_valid(_target) else null
	shot.skill = action
	shot.speed = action.projectile_speed if action.projectile_speed > 0.0 else config.projectile_speed
	shot.fixed = action.action == HeroSkill.Action.FLASK
	shot.destination = point + action.projectile_landing_offset
	shot.arc_height = action.projectile_arc
	shot.visual_offset = action.projectile_visual_offset
	shot.magic = config.attack == HeroConfig.Attack.MAGIC
	shot.launch_origin = global_position + config.animation.thrust_origin
	shot.impact = _impact.bind(action, effective_power())
	projectile_requested.emit(shot, shot.launch_origin)
	for spec in action.effects:
		if spec != null and spec.event == HeroActionEffect.Event.FLIGHT and spec.valid_sheet():
			shot.flight_visual = HeroCombatVfx.spawn(spec, shot, shot.global_position, _direction, action.duration)
			shot.flight_aim = spec.aim
			shot.flight_offset = shot.flight_visual.global_position - shot.global_position
			shot.sprite_effect = true
			break


func _impact(target: CombatTarget, point: Vector2, action: HeroSkill, cast_power: float) -> void:
	if not health.is_alive():
		return
	var center := target.global_position if action.action != HeroSkill.Action.FLASK and is_instance_valid(target) else point
	var area := _make_area(action, center)
	_emit_effects(action, HeroActionEffect.Event.IMPACT, point, center)
	if action.action == HeroSkill.Action.FLASK:
		_apply_damage_area(action, area, cast_power, true)
		return
	if not is_instance_valid(target) or not target.is_targetable():
		return
	target.receive_damage((action.flat_damage + cast_power * action.damage) * _skill_scale(action))
	_count_hits(action, 1)
	if action.radius > 0.0 and action.secondary > 0.0:
		var nearby := area.targets(_group.live_targets(), 0)
		nearby.erase(target)
		if action.limit > 0 and nearby.size() > action.limit:
			nearby.resize(action.limit)
		for enemy in nearby:
			enemy.receive_damage((action.flat_damage + cast_power * action.secondary) * _skill_scale(action))
		_count_hits(action, nearby.size())
	_show_area(area)


func _apply_damage_area(action: HeroSkill, area: HeroActionArea, cast_power: float, first: bool) -> void:
	if first and action.leaves_damage_area():
		var placed := false
		for spec in action.effects:
			if spec == null or spec.placement_damage_radius_ratio <= 0.0 or spec.placements.is_empty():
				continue
			placed = true
			for index in spec.placements.size():
				var focus := HeroActionArea.new()
				focus.shape = HeroSkill.Action.CIRCLE
				focus.origin = spec.placement_point(area.origin, action.radius, index)
				focus.radius = action.radius * spec.placement_damage_radius_ratio
				focus.uses_impact_point = area.uses_impact_point
				_schedule_pulse(action, focus, cast_power, spec.placement_delay(index), spec.sequence_duration(), true)
		if not placed:
			_schedule_pulse(action, area, cast_power, 0.0, action.duration, false)
		if action.execution_duration > 0.0:
			_channel_left = maxf(0.0, action.execution_duration - (_hit_frames[0] - action.animation_first_frame) / _windup_fps)
		if placed:
			return
	_damage_targets(action, area, cast_power, false)
	_show_area(area)


func _damage_targets(action: HeroSkill, area: HeroActionArea, cast_power: float, pulsing: bool) -> void:
	var multiplier := action.damage
	var scale_value := action.initial_damage_scale
	if pulsing:
		multiplier = action.damage * action.pulse_attack_scale if action.pulse_attack_scale > 0.0 \
			else action.secondary * action.pulse_secondary_scale
		scale_value = 1.0
	if scale_value <= 0.0:
		return
	var limit := 0 if action == _basic else action.limit
	if pulsing and limit > 0:
		limit += action.pulse_limit_bonus
	var targets := area.targets(_group.live_targets(), limit)
	var landed := 0
	for index in targets.size():
		var amount := multiplier
		if not pulsing and index > 0 and action.action == HeroSkill.Action.LINE \
				and not action.leaves_damage_area() and action.secondary > 0.0:
			amount = action.secondary
		var damage := maxf(0.0, (action.flat_damage + cast_power * amount) * scale_value * _skill_scale(action))
		if damage > 0.0:
			targets[index].receive_damage(damage)
			landed += 1
	_count_hits(action, landed)


func _schedule_pulse(action: HeroSkill, area: HeroActionArea, cast_power: float, delay: float,
		duration: float, initial: bool) -> void:
	var pulse := Pulse.new()
	pulse.action = action
	pulse.area = area
	pulse.power = cast_power
	pulse.left = action.hits if action.hits > 1 else -1
	pulse.duration = delay + duration
	pulse.next_hit = delay if initial else delay + action.tick_interval
	pulse.first = initial
	_pulses.append(pulse)


func _advance_pulses(delta: float) -> void:
	for index in range(_pulses.size() - 1, -1, -1):
		var pulse := _pulses[index]
		pulse.elapsed += delta
		while pulse.next_hit <= minf(pulse.duration, pulse.elapsed) + 0.000001 and pulse.left != 0:
			_damage_targets(pulse.action, pulse.area, pulse.power, not pulse.first)
			_show_area(pulse.area)
			if not pulse.first and pulse.left > 0:
				pulse.left -= 1
			pulse.first = false
			pulse.next_hit += pulse.action.tick_interval
		if pulse.left == 0 or pulse.elapsed >= pulse.duration:
			_pulses.remove_at(index)


func _cancel_channel() -> void:
	if _channel_left > 0.0:
		for index in range(_pulses.size() - 1, -1, -1):
			if _pulses[index].action.execution_duration > 0.0:
				_pulses.remove_at(index)
	_channel_left = 0.0


func _apply_support(action: HeroSkill, area: HeroActionArea) -> void:
	for ally in allies:
		if not ally.health.is_alive():
			continue
		var point := ally.global_position
		var area_point := point + ally.config.animation.thrust_origin if area.uses_impact_point else point
		if not area.contains(area_point):
			continue
		match action.action:
			HeroSkill.Action.HEAL:
				ally.health.heal(ally.health.maximum * action.magnitude * _skill_scale(action))
				ally._blessing = SkillStatus.new(action.duration, 0, action.blessing_power * _skill_scale(action))
			HeroSkill.Action.ANTHEM:
				ally._anthem = SkillStatus.new(action.duration, 0, action.magnitude * _skill_scale(action))
			HeroSkill.Action.JUDGMENT:
				ally.health.shield = maxf(ally.health.shield, ally.health.maximum * action.magnitude * _skill_scale(action))
				ally._shield_left = action.duration
		_emit_effects(action, HeroActionEffect.Event.ALLY, point, point, ally)
	_show_area(area)


func _advance_statuses(delta: float) -> void:
	if _blessing != null:
		_blessing.remaining -= delta
		if _blessing.remaining <= 0.0:
			_blessing = null
	if _anthem != null:
		_anthem.remaining -= delta
		if _anthem.remaining <= 0.0:
			_anthem = null
	if _shield_left > 0.0:
		_shield_left -= delta
		if _shield_left <= 0.0:
			health.shield = 0.0


func _count_hits(action: HeroSkill, count: int) -> void:
	if action == _basic:
		basic_hits += count
	else:
		skill_hits += count


func _show_area(area: HeroActionArea) -> void:
	_area = area
	_area_left = 0.16
	queue_redraw()


func _emit_effects(action: HeroSkill, event: HeroActionEffect.Event, target_point: Vector2,
		area_point: Vector2, ally: BattleHero = null) -> void:
	for spec in action.effects:
		if spec == null or spec.event != event or not spec.valid_sheet():
			continue
		var point := global_position
		match spec.origin:
			HeroActionEffect.Origin.TARGET, HeroActionEffect.Origin.TARGET_CENTER:
				point = target_point
			HeroActionEffect.Origin.GROUND:
				point = area_point
			HeroActionEffect.Origin.WEAPON:
				point += config.animation.thrust_origin
		if ally != null:
			point = ally.global_position
		var parent: Node2D = get_parent()
		if spec.follow:
			parent = ally if ally != null else self
		var count := maxi(1, spec.placements.size())
		for index in count:
			var where := spec.placement_point(point, action.radius, index)
			var delay := spec.placement_delay(index)
			if event == HeroActionEffect.Event.START:
				delay += maxf(0.0, (spec.emission_frame - action.animation_first_frame) / _windup_fps)
			if delay > 0.0:
				get_tree().create_timer(delay, false, true).timeout.connect(
					_play_delayed.bind(spec, parent, where, _direction, action.duration, _cue_generation))
			else:
				HeroCombatVfx.spawn(spec, parent, where, _direction, action.duration)


func _play_delayed(spec: HeroActionEffect, parent: Node2D, point: Vector2, direction: Vector2,
		duration: float, generation: int) -> void:
	if generation == _cue_generation and is_instance_valid(parent) and health.is_alive():
		HeroCombatVfx.spawn(spec, parent, point, direction, duration)


func play_effect(spec: HeroActionEffect, point: Vector2) -> void:
	HeroCombatVfx.spawn(spec, get_parent(), point, _direction, 0.0)


func clear_actions() -> void:
	_cue_generation += 1
	_action = null
	_target = null
	_channel_left = 0.0
	_pulses.clear()
	_area_left = 0.0
	visual.stop_timed_action()
	for child in get_children():
		if child is HeroCombatVfx:
			child.queue_free()
	queue_redraw()


func _die(show_death := true) -> void:
	_group.unregister_target(ally_target)
	set_deferred("collision_layer", 0)
	set_deferred("collision_mask", 0)
	_action = null
	_pulses.clear()
	if show_death:
		visual.show_faint()
		_effects.play_hero(visual, null, config.animation.faint_hold)
	hide()
	departed.emit(self)


func expire_field_summon(show_death := true) -> void:
	if field_summon and health.is_alive():
		health.current = 0.0
		_die(show_death)


func set_hover_feedback(enabled: bool) -> void:
	if _hover_feedback != enabled:
		_hover_feedback = enabled
		queue_redraw()


func _draw() -> void:
	if _hover_feedback:
		var points := PackedVector2Array()
		for index in range(33):
			var angle := TAU * index / 32.0
			points.append(Vector2(cos(angle) * 17.0, sin(angle) * 7.0))
		draw_polyline(points, Color(0.08, 0.06, 0.03, 0.8), 3.0, true)
		draw_polyline(points, Color(0.94, 0.79, 0.48, 0.95), 1.5, true)
	if _area_left > 0.0:
		var points := _area.outline()
		for index in points.size():
			points[index] = to_local(points[index])
		if points.size() > 2:
			draw_colored_polygon(points, Color(0.92, 0.75, 0.44, 0.35))
