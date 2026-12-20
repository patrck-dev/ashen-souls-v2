class_name FieldCardAimIndicator
extends Node2D

const Fill := Color(0.9, 0.12, 0.12, 0.18)

var _radius := 0.0
var _whole_field := false
var _rectangle: Rect2
var fill := Fill

func present(area: FieldCardArea) -> void:
	_whole_field = area.whole_field
	if _whole_field:
		scale = Vector2.ONE
		global_position = area.bounds.position
		_rectangle = Rect2(Vector2.ZERO, area.bounds.size)
		show()
		queue_redraw()
		return
	if area.axes.x <= 0.0:
		hide()
		return
	_radius = area.axes.x
	global_position = area.center
	scale = Vector2(1.0, area.axes.y / _radius)
	show()
	queue_redraw()


func _draw() -> void:
	if _whole_field:
		draw_rect(_rectangle, fill)
	elif _radius > 0.0:
		draw_circle(Vector2.ZERO, _radius, fill, true, -1.0, true)
