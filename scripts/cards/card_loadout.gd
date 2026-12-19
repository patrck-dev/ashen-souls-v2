class_name CardLoadout
extends Resource

@export_range(1, 5) var hand_limit := 3
@export_range(1, 10) var energy_limit := 3
@export_range(0, 10) var initial_energy := 1
@export_range(1, 30) var essence_per_energy := 4
@export var initial_hand: Array[BattleCard]
@export var pool: Array[BattleCard]
