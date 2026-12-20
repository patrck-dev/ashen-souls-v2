class_name FieldCardStatus
extends RefCounted
## Timed modifiers on a single health component. The executor advances only active recipients.

enum Kind { ATTACK, SPEED, COOLDOWN, REDUCTION, SHIELD }

class Entry:
	var kind: Kind
	var seconds: float
	var value: float

var _entries: Dictionary[StringName, Entry] = {}
var attack_bonus := 0.0
var attack_speed_bonus := 0.0
var cooldown_reduction := 0.0
var damage_reduction := 0.0

func apply(source: StringName, kind: Kind, value: float, duration: float) -> void:
	var key := StringName("%s:%d" % [source, kind])
	var entry := Entry.new()
	entry.kind = kind
	entry.seconds = duration
	entry.value = value
	_entries[key] = entry
	_recalculate()


func advance(delta: float) -> bool:
	var expired := false
	for key in _entries.keys():
		var entry := _entries[key]
		entry.seconds -= delta
		if entry.seconds <= 0.000001:
			_entries.erase(key)
			expired = true
	if expired:
		_recalculate()
	return not _entries.is_empty()


func absorb(amount: float) -> float:
	var remaining := amount
	for key in _entries:
		var entry := _entries[key]
		if entry.kind != Kind.SHIELD:
			continue
		var absorbed := minf(remaining, entry.value)
		entry.value -= absorbed
		remaining -= absorbed
		if remaining <= 0.0:
			break
	return amount - remaining


func _recalculate() -> void:
	attack_bonus = 0.0
	attack_speed_bonus = 0.0
	cooldown_reduction = 0.0
	damage_reduction = 0.0
	for key in _entries:
		var entry := _entries[key]
		var value := entry.value
		match entry.kind:
			Kind.ATTACK: attack_bonus += value
			Kind.SPEED: attack_speed_bonus += value
			Kind.COOLDOWN: cooldown_reduction += value
			Kind.REDUCTION: damage_reduction += value
