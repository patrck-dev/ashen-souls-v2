extends Control

signal aim_changed(slot: int)
signal cast_started
signal cast_finished(success: bool)
var evaluate: Callable
var play: Callable
var preview: Callable
var find_card_at: Callable
var blocks_target: Callable
var _payload: Dictionary
var drag_active := false


func _input(event: InputEvent) -> void:
	if not find_card_at.is_valid():
		return
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE and drag_active:
		cancel_drag()
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if drag_active:
			if not blocks_target.call(event.position) and evaluate.call(_payload.slot, _payload.definition, event.position):
				var payload := _payload.duplicate()
				cast_started.emit()
				var success: bool = play.call(payload.slot, payload.definition, event.position)
				cancel_drag()
				cast_finished.emit(success)
			get_viewport().set_input_as_handled()
		else:
			_payload = find_card_at.call(event.position)
			if _payload.is_empty():
				return
			drag_active = true
			aim_changed.emit(_payload.slot)
			preview.call(_payload.definition, event.position)
			get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion and drag_active:
		preview.call(_payload.definition, event.position)
		get_viewport().set_input_as_handled()


func cancel_drag() -> void:
	var was_active := drag_active
	_payload.clear()
	drag_active = false
	if preview.is_valid():
		preview.call(null, Vector2.ZERO)
	if was_active:
		aim_changed.emit(-1)
