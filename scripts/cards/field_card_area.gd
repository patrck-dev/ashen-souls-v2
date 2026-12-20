class_name FieldCardArea
extends RefCounted

var bounds: Rect2
var center: Vector2
var axes: Vector2
var whole_field: bool


func _init(arena: Rect2, requested: Vector2, percent: int) -> void:
	bounds = arena
	whole_field = percent >= 100
	if whole_field or percent <= 0:
		center = arena.get_center()
		return
	# The ellipse has the requested area and the aspect ratio of the arena.
	axes = arena.size * sqrt(float(percent) / (100.0 * PI))
	center = requested.clamp(arena.position + axes, arena.end - axes)


func contains(point: Vector2) -> bool:
	if whole_field:
		return true
	return axes.x > 0.0 and axes.y > 0.0 and GroundArea.ellipse_distance_squared(point - center, axes) <= 1.0


func outline() -> PackedVector2Array:
	var points := PackedVector2Array()
	for index in 65:
		points.append(center + Vector2.from_angle(TAU * index / 64.0) * axes)
	return points


func distributed_points(count: int, phase := 0.0) -> PackedVector2Array:
	var points := PackedVector2Array()
	if count <= 0:
		return points
	var radii := bounds.size * 0.46 if whole_field else axes * 0.88
	for index in count:
		var radius := sqrt((index + 0.5) / count)
		points.append(center + Vector2.from_angle(index * 2.39996323 + phase) * radii * radius)
	return points
