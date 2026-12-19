extends Control

const DRAG_THRESHOLD_SQUARED := 64.0

var evaluate: Callable
var play: Callable
var preview: Callable
var find_card_at: Callable
var _payload: Dictionary
var _origin: Vector2
var drag_active := false


func _input(event: InputEvent) -> void:
	if not find_card_at.is_valid():
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_payload = find_card_at.call(event.position)
			if _payload.is_empty():
				return
			_origin = event.position
			get_viewport().set_input_as_handled()
		elif not _payload.is_empty():
			if drag_active and evaluate.call(_payload.slot, _payload.definition, event.position):
				play.call(_payload.slot, _payload.definition, event.position)
			cancel_drag()
			get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion and not _payload.is_empty():
		if drag_active or event.position.distance_squared_to(_origin) >= DRAG_THRESHOLD_SQUARED:
			drag_active = true
			preview.call(_payload.definition, event.position)
		get_viewport().set_input_as_handled()
	elif event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE \
			and not _payload.is_empty():
		cancel_drag()
		get_viewport().set_input_as_handled()


func cancel_drag() -> void:
	_payload.clear()
	drag_active = false
	if preview.is_valid():
		preview.call(null, Vector2.ZERO)
