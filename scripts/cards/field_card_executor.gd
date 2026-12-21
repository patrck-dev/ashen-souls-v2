class_name FieldCardExecutor
extends RefCounted

const EnemyGroup := preload("res://scripts/combat/lightweight_enemy_group.gd")
const Status := preload("res://scripts/cards/field_card_status.gd")

class Cast:
	var card: FieldCard
	var area: FieldCardArea
	var attack: float
	var priority: BattleHero
	var summon_points: PackedVector2Array
	var phase: float
	var hits := 0
	var indicator: FieldCardAimIndicator
	const INDICATOR_DURATION := 0.5
	var indicator_time_left := INDICATOR_DURATION
	var active_traps := 0
	var extra_trap_markers: Array[int] = []

class Pulse:
	var cast: Cast
	var effect: Dictionary
	var interval: float
	var until_next: float
	var count: int

class Trap:
	var card: FieldCard
	var cast: Cast
	var point: Vector2
	var remaining: float
	var marker: int
	var damage: float

var trap_contact_radius := 18.0
var trap_blast_radius := 54.0
var spawn_spacing := 26.0
var rng := RandomNumberGenerator.new()

var _enemies: EnemyGroup
var _get_roster: Callable
var _tower: CombatHealth
var _tower_actor: Node2D
var _can_spawn: Callable
var _spawn: Callable
var _vfx: FieldCardVfx
var _pulses: Array[Pulse] = []
var _traps: Array[Trap] = []
var _recipients: Array[CombatHealth] = []
var _summons: Array[BattleHero] = []
var _active_areas: Array[Cast] = []


func _init(enemies: EnemyGroup, roster: Callable, tower: CombatHealth, tower_actor: Node2D,
		can_spawn: Callable, spawn: Callable, vfx: FieldCardVfx) -> void:
	_enemies = enemies
	_get_roster = roster
	_tower = tower
	_tower_actor = tower_actor
	_can_spawn = can_spawn
	_spawn = spawn
	_vfx = vfx
	rng.randomize()


func can_confirm(card: FieldCard, point: Vector2, bounds: Rect2) -> bool:
	var heroes: Array[BattleHero] = _get_roster.call()
	if card.arena_percent <= 0 and _caster(card, heroes) == null:
		return false
	if card.activation == FieldCard.Activation.MANUAL and not bounds.has_point(point):
		return false
	var percent := 100.0 if card.activation == FieldCard.Activation.RANDOM else card.arena_percent
	var cast := _make_cast(card, FieldCardArea.new(bounds, point, percent), heroes, 0.0)
	return _has_effect(cast, heroes)


func prepare(card: FieldCard, point: Vector2, bounds: Rect2) -> Cast:
	if card.activation == FieldCard.Activation.MANUAL and not bounds.has_point(point):
		return null
	var heroes: Array[BattleHero] = _get_roster.call()
	var caster := _caster(card, heroes)
	if card.arena_percent <= 0 and caster == null:
		return null
	var attempts := 12 if card.activation == FieldCard.Activation.RANDOM else 1
	for attempt in attempts:
		var center := bounds.get_center() if card.activation == FieldCard.Activation.CENTER else point
		var area := FieldCardArea.new(bounds, center, card.arena_percent)
		if card.activation == FieldCard.Activation.RANDOM:
			var minimum := bounds.position + area.axes
			var maximum := bounds.end - area.axes
			area.center = Vector2(rng.randf_range(minimum.x, maximum.x), rng.randf_range(minimum.y, maximum.y))
		var cast := _make_cast(card, area, heroes, rng.randf_range(0.0, TAU))
		if _has_effect(cast, heroes):
			cast.attack = caster.effective_power() if caster != null else _class_base_attack(card.hero_id)
			return cast
	return null


func _make_cast(card: FieldCard, area: FieldCardArea, heroes: Array[BattleHero], phase: float) -> Cast:
	var cast := Cast.new()
	cast.card = card
	cast.area = area
	cast.phase = phase
	for hero in heroes:
		if cast.priority == null or hero.health.current / hero.health.maximum < cast.priority.health.current / cast.priority.health.maximum:
			cast.priority = hero
	for effect in card.effects:
		if effect.kind != "summon_skeletons" or card.hero_id != &"necromancer":
			continue
		var count := int(effect.count)
		var offsets: Array = card.visual_setup.get("summon_offsets", [])
		if not offsets.is_empty():
			for slot in offsets:
				var point := area.center + Vector2(float(slot[0]), float(slot[1]))
				if area.contains(point) and _can_spawn.call(point):
					cast.summon_points.append(point)
			continue
		var candidates := area.distributed_points(count * 9, phase)
		if cast.card.visual_setup.get("mode", "") == "summons":
			candidates.insert(0, area.center)
		for candidate in candidates:
			if not _can_spawn.call(candidate):
				continue
			var separated := true
			for assigned in cast.summon_points:
				if candidate.distance_squared_to(assigned) < spawn_spacing * spawn_spacing:
					separated = false
					break
			if separated:
				cast.summon_points.append(candidate)
			if cast.summon_points.size() == count:
				break
	return cast


func _caster(card: FieldCard, heroes: Array[BattleHero]) -> BattleHero:
	for hero in heroes:
		if hero.config.id == card.hero_id:
			return hero
	return null


func _class_base_attack(hero_id: StringName) -> float:
	var definition := load("res://data/heroes/%s.tres" % hero_id) as HeroConfig
	return definition.base_attack() if definition != null else 0.0


func _has_effect(cast: Cast, heroes: Array[BattleHero]) -> bool:
	if cast.card.arena_percent > 0:
		for effect in cast.card.effects:
			if effect.kind == "summon_skeletons" and cast.summon_points.size() != int(effect.count):
				return false
		return true
	var eligible := false
	for effect in cast.card.effects:
		match effect.kind:
			"summon_skeletons":
				if cast.summon_points.size() != int(effect.count):
					return false
				eligible = true
			"contact_traps":
				eligible = true
			"damage", "periodic_damage", "execute":
				for enemy in _enemies.live_targets():
					if enemy.is_targetable() and cast.area.contains(enemy.global_position):
						eligible = true
						break
			"heal", "priority_heal", "periodic_heal":
				for health in _health_targets(cast, effect, heroes):
					if health.current < health.maximum or effect.kind == "periodic_heal":
						eligible = true
						break
			"heal_per_hit":
				pass
			_:
				if not _health_targets(cast, effect, heroes).is_empty():
					eligible = true
	return eligible


func execute(cast: Cast) -> void:
	var heroes: Array[BattleHero] = _get_roster.call()
	for effect in cast.card.effects:
		var delay := float(effect.get("delay_seconds", 0.0))
		if delay > 0.0:
			_schedule(cast, effect, delay, 1)
			continue
		match effect.kind:
			"damage":
				var count := maxi(1, int(effect.get("wave_count", 1)))
				var repetitions := int(effect.get("repeat_series", 1))
				if count == 1:
					_resolve(cast, effect, heroes)
					for repeat_index in range(1, repetitions):
						_schedule(cast, effect, cast.card.reference_duration_seconds * repeat_index, 1)
				else:
					var portion := effect.duplicate()
					portion.attack_percent = float(effect.attack_percent) / count
					var timing := cast.card.damage_wave_timing(effect)
					for repeat_index in repetitions:
						var start := timing.x + cast.card.reference_duration_seconds * repeat_index
						_schedule(cast, portion, timing.y, count, start)
			"periodic_damage", "periodic_heal":
				_schedule(cast, effect, float(effect.pulse_interval_seconds), int(effect.pulse_count))
			"contact_traps":
				_set_traps(cast, effect)
			"summon_skeletons":
				for point in cast.summon_points:
					var skeleton: BattleHero = _spawn.call(point, float(effect.duration_seconds))
					_summons.append(skeleton)
			_:
				_resolve(cast, effect, heroes)
	if cast.card.arena_percent > 0:
		cast.indicator = _vfx.mark_active_area(cast.area, cast.card.area_selection_color())
		_active_areas.append(cast)
	_vfx.cast(cast.card, cast.area, heroes, _tower_actor, cast.priority, cast.summon_points, cast.phase)


func _schedule(cast: Cast, effect: Dictionary, interval: float, count: int, first_delay := -1.0) -> void:
	var pulse := Pulse.new()
	pulse.cast = cast
	pulse.effect = effect
	pulse.interval = maxf(0.001, interval)
	pulse.until_next = first_delay if first_delay >= 0.0 else pulse.interval
	pulse.count = count
	_pulses.append(pulse)


func _resolve(cast: Cast, effect: Dictionary, heroes: Array[BattleHero]) -> void:
	match effect.kind:
		"damage", "periodic_damage", "execute":
			cast.hits += _damage(cast, effect)
		"heal", "priority_heal", "periodic_heal", "heal_per_hit":
			var percent := 0.0
			match effect.kind:
				"heal": percent = float(effect.max_hp_percent)
				"priority_heal": percent = float(effect.extra_max_hp_percent)
				"periodic_heal": percent = float(effect.max_hp_percent_per_pulse)
				"heal_per_hit": percent = minf(cast.hits * float(effect.max_hp_percent_per_enemy), float(effect.max_hp_percent_cap))
			for health in _health_targets(cast, effect, heroes):
				health.heal(health.maximum * percent * 0.01, 0, false)
		_:
			for health in _health_targets(cast, effect, heroes):
				_apply_status(health, cast.card.id, effect)


func _damage(cast: Cast, effect: Dictionary) -> int:
	var hit := 0
	var enemies := _enemies.live_targets()
	for index in range(enemies.size() - 1, -1, -1):
		var enemy := enemies[index]
		if not enemy.is_targetable() or not cast.area.contains(enemy.global_position):
			continue
		var percent := float(effect.get("attack_percent", effect.get("attack_percent_per_pulse", 0.0)))
		if effect.kind == "execute":
			if enemy.species.kind == EnemySpecies.Kind.COMMON and enemy.current_hp() <= enemy.stats.max_hp * float(effect.common_hp_threshold_percent) * 0.01:
				hit += int(enemy.execute_common())
				continue
			percent = float(effect.fallback_attack_percent)
		if enemy.take_damage(cast.attack * percent * 0.01) > 0.0:
			hit += 1
	return hit


func _health_targets(cast: Cast, effect: Dictionary, heroes: Array[BattleHero]) -> Array[CombatHealth]:
	var result: Array[CombatHealth] = []
	var targets: Array = effect.targets
	for hero in heroes:
		if "living_heroes" in targets or ("living_heroes_in_area" in targets and cast.area.contains(hero.global_position)) \
				or (("most_injured_living_hero" in targets or "priority_living_hero" in targets) and hero == cast.priority) \
				or ("other_living_heroes" in targets and hero != cast.priority):
			result.append(hero.health)
	if "tower" in targets and _tower.is_alive():
		result.append(_tower)
	return result


func _apply_status(health: CombatHealth, source: StringName, effect: Dictionary) -> void:
	var kind: Status.Kind
	var magnitude: float
	match effect.kind:
		"attack_buff":
			kind = Status.Kind.ATTACK
			magnitude = float(effect.increase_percent) * 0.01
		"attack_speed_buff":
			kind = Status.Kind.SPEED
			magnitude = float(effect.increase_percent) * 0.01
		"skill_cooldown_buff":
			kind = Status.Kind.COOLDOWN
			magnitude = float(effect.reduction_percent) * 0.01
		"damage_reduction":
			kind = Status.Kind.REDUCTION
			magnitude = float(effect.reduction_percent) * 0.01
		"shield", "priority_shield", "secondary_shield":
			kind = Status.Kind.SHIELD
			magnitude = health.maximum * float(effect.max_hp_percent) * 0.01
		_:
			return
	if health.field_card_status == null:
		health.field_card_status = Status.new()
		_recipients.append(health)
	health.field_card_status.apply(source, kind, magnitude, float(effect.duration_seconds))


func _set_traps(cast: Cast, effect: Dictionary) -> void:
	var count := int(effect.count)
	var total := maxi(count, int(cast.card.visual_setup.get("count", count)))
	var points := cast.area.mirrored_points(total, cast.phase)
	for index in count:
		var point := points[index]
		var trap := Trap.new()
		trap.card = cast.card
		trap.cast = cast
		trap.point = point
		trap.damage = cast.attack * float(effect.attack_percent_per_detonation) * 0.01
		trap.remaining = float(effect.duration_seconds)
		trap.marker = _vfx.trap_marker(cast.card, point, trap.remaining)
		_traps.append(trap)
		cast.active_traps += 1
	for index in range(count, points.size()):
		cast.extra_trap_markers.append(_vfx.trap_marker(cast.card, points[index], float(effect.duration_seconds)))


func advance(delta: float) -> void:
	for index in range(_recipients.size() - 1, -1, -1):
		var health := _recipients[index]
		if is_instance_valid(health):
			if health.is_alive() and health.field_card_status.advance(delta):
				continue
			health.field_card_status = null
		_recipients.remove_at(index)
	for index in range(_pulses.size() - 1, -1, -1):
		var pulse := _pulses[index]
		pulse.until_next -= delta
		while pulse.until_next <= 0.000001 and pulse.count > 0:
			var heroes: Array[BattleHero] = _get_roster.call()
			_resolve(pulse.cast, pulse.effect, heroes)
			pulse.count -= 1
			pulse.until_next += pulse.interval
		if pulse.count == 0:
			_pulses.remove_at(index)
	for index in range(_traps.size() - 1, -1, -1):
		var trap := _traps[index]
		trap.remaining -= delta
		if trap.remaining > 0.000001 and not _detonate_on_contact(trap):
			continue
		_vfx.finish_marker(trap.marker)
		trap.cast.active_traps -= 1
		if trap.cast.active_traps == 0:
			for marker in trap.cast.extra_trap_markers:
				_vfx.finish_marker(marker)
		_traps.remove_at(index)
	for index in range(_active_areas.size() - 1, -1, -1):
		var cast := _active_areas[index]
		cast.indicator_time_left -= delta
		if cast.indicator_time_left <= 0.0:
			_remove_active_area(index)
		else:
			cast.indicator.modulate.a = cast.indicator_time_left / Cast.INDICATOR_DURATION
	for index in range(_summons.size() - 1, -1, -1):
		if not is_instance_valid(_summons[index]) or not _summons[index].health.is_alive():
			_summons.remove_at(index)


func _detonate_on_contact(trap: Trap) -> bool:
	var enemies := _enemies.live_targets()
	for enemy in enemies:
		if not enemy.is_targetable() or not GroundArea.contains(enemy.global_position, trap.point, trap_contact_radius * trap_contact_radius):
			continue
		for index in range(enemies.size() - 1, -1, -1):
			var victim := enemies[index]
			if victim.is_targetable() and GroundArea.contains(victim.global_position, trap.point, trap_blast_radius * trap_blast_radius):
				victim.take_damage(trap.damage)
		_vfx.trap_impact(trap.card, trap.point)
		return true
	return false


func _remove_active_area(index: int) -> void:
	var indicator := _active_areas[index].indicator
	indicator.hide()
	indicator.queue_free()
	_active_areas.remove_at(index)


func clear(finish_visuals := false) -> void:
	for index in range(_active_areas.size() - 1, -1, -1):
		_remove_active_area(index)
	_pulses.clear()
	_traps.clear()
	for health in _recipients:
		if is_instance_valid(health):
			health.field_card_status = null
	_recipients.clear()
	for actor in _summons:
		if is_instance_valid(actor):
			actor.expire_field_summon(false)
	_summons.clear()
	if finish_visuals:
		_vfx.finish_started()
	else:
		_vfx.clear()
