class_name WaveDirector
extends RefCounted

signal phase_changed
signal won

enum Phase { ACTIVE, INTERMISSION, CLEANUP, COMPLETE }

var stage: StageDefinition
var phase := Phase.ACTIVE
var wave_index: int
var elapsed: float
var interval_left: float
var intermission_can_end := true
var accepted: int
var skipped: int
## Species of the current synchronous spawn request.
var spawn_species_id: StringName
var _remaining: PackedInt32Array
var _retry_left: float
var wave_kills: int
var wave_target: int
var _wave_accepted: int


func _init(definition: StageDefinition) -> void:
	stage = definition
	_prepare_wave()


func advance(delta: float, number_alive: int, spawn_enemy: Callable) -> void:
	match phase:
		Phase.ACTIVE:
			var wave := stage.waves[wave_index]
			_retry_left -= delta
			if _retry_left <= 0.000001:
				_retry_left = 0.15
				for index in wave.entries.size():
					var entry := wave.entries[index]
					if entry.at_seconds > elapsed or _remaining[index] == 0:
						continue
					var attempted := _remaining[index]
					for attempt in attempted:
						spawn_species_id = entry.species_id
						if spawn_enemy.call(entry.sector, accepted):
							_remaining[index] -= 1
							accepted += 1
							_wave_accepted += 1
						else:
							break
			if stage.kill_driven:
				elapsed += delta
				if _wave_accepted == wave_target and wave_kills == wave_target:
					_finish_wave()
				return
			elapsed = minf(elapsed + delta, wave.duration)
			if elapsed + 0.000001 >= wave.duration:
				for remaining in _remaining:
					skipped += remaining
					if remaining > 0:
						push_warning("Wave %d: %d scheduled enemies not admitted" % [wave_index + 1, remaining])
				_finish_wave()
		Phase.INTERMISSION:
			interval_left = maxf(0.0, interval_left - delta)
			if interval_left <= 0.000001 and intermission_can_end:
				wave_index += 1
				_prepare_wave()
				_change_phase(Phase.ACTIVE)
		Phase.CLEANUP:
			if number_alive == 0:
				_change_phase(Phase.COMPLETE)
				won.emit()


func progress_for(index: int) -> float:
	if index < wave_index:
		return 1.0
	if index > wave_index:
		return 0.0
	if stage.kill_driven:
		return float(wave_kills) / maxi(1, wave_target)
	return elapsed / stage.waves[index].duration


func record_kill() -> void:
	if stage.kill_driven and phase == Phase.ACTIVE and wave_kills < _wave_accepted:
		wave_kills += 1


func _finish_wave() -> void:
	if wave_index + 1 == stage.waves.size():
		_change_phase(Phase.CLEANUP)
	else:
		interval_left = stage.intermission_seconds
		_change_phase(Phase.INTERMISSION)


func _prepare_wave() -> void:
	wave_kills = 0
	wave_target = 0
	_wave_accepted = 0
	elapsed = 0.0
	_retry_left = 0.0
	_remaining.clear()
	for entry in stage.waves[wave_index].entries:
		_remaining.append(entry.count)
		wave_target += entry.count


func _change_phase(next: Phase) -> void:
	phase = next
	phase_changed.emit()
