class_name FieldCardArea
extends RefCounted

var bounds: Rect2
var center: Vector2
var axes: Vector2
var whole_field: bool


func _init(arena: Rect2, requested: Vector2, percent: float) -> void:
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


func distributed_points(count: int, phase := 0.0) -> PackedVector2Array:
	var points := PackedVector2Array()
	if count <= 0:
		return points
	var radii := bounds.size * 0.46 if whole_field else axes * 0.88
	for index in count:
		var radius := sqrt((index + 0.5) / count)
		points.append(center + Vector2.from_angle(index * 2.39996323 + phase) * radii * radius)
	return points


func ring_points(outer: int, inner: int, phase: float) -> PackedVector2Array:
	var points := PackedVector2Array()
	for index in outer:
		points.append(center + Vector2.from_angle(phase + TAU * index / outer) * axes * 0.79)
	for index in inner:
		points.append(center + Vector2.from_angle(phase + PI * 0.5 + TAU * index / inner) * axes * 0.31)
	return points


func mirrored_points(count: int, phase: float) -> PackedVector2Array:
	var points := PackedVector2Array()
	var pairs := count >> 1
	for index in pairs:
		var radius := sqrt((pairs - index - 0.5) / pairs) * 0.88
		var offset := Vector2.from_angle(phase + index * 2.39996323) * axes * radius
		points.append(center + offset)
		points.append(center - offset)
	if count % 2 != 0:
		points.append(center)
	return points


func visual_points(count: int, phase: float, random: RandomNumberGenerator = null) -> PackedVector2Array:
	if not whole_field and random == null:
		return distributed_points(count, phase)
	var points := PackedVector2Array()
	if count <= 0:
		return points
	var columns := maxi(1, ceili(sqrt(count * bounds.size.x / bounds.size.y)))
	var rows := ceili(float(count) / columns)
	for index in count:
		var jitter_x := random.randf_range(0.2, 0.8) if random != null else 0.5
		var jitter_y := random.randf_range(0.2, 0.8) if random != null else 0.5
		if whole_field:
			var uv := Vector2((index % columns + jitter_x) / columns,
				(floori(float(index) / columns) + jitter_y) / rows)
			points.append(bounds.position + bounds.size * uv)
		else:
			var fraction := sqrt((index + jitter_x) / count)
			var angle := index * 2.39996323 + phase + (jitter_y - 0.5) * 0.65
			points.append(center + Vector2.from_angle(angle) * axes * fraction * 0.88)
	if random != null:
		for index in range(points.size() - 1, 0, -1):
			var other := random.randi_range(0, index)
			var temporary := points[index]
			points[index] = points[other]
			points[other] = temporary
	return points
