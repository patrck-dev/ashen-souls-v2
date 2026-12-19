class_name WaveDefinition
extends Resource

@export_range(1.0, 120.0, 0.1) var duration := 16.0
## As entradas disparam em ordem cronológica. Tempos iguais formam uma entrada simultânea.
@export var entries: Array[WaveEntry]
