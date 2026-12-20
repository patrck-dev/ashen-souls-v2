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
var automatic_target: Callable
var auto_pending := false
var _aim_generation := 0


func _input(event: InputEvent) -> void:
	if not find_card_at.is_valid():
		return
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE and drag_active:
		cancel_drag()
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if drag_active:
			if auto_pending:
				get_viewport().set_input_as_handled()
				return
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
			var card: BattleCard = _payload.definition
			auto_pending = automatic_target.is_valid() and (
				(card is CompositionCard and card.action == CompositionCard.Action.UPGRADE)
				or (card is FieldCard and card.activation != FieldCard.Activation.MANUAL))
			aim_changed.emit(_payload.slot)
			if auto_pending:
				_auto_cast(_aim_generation)
			else:
				preview.call(card, event.position)
			get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion and drag_active:
		if not auto_pending:
			preview.call(_payload.definition, event.position)
		get_viewport().set_input_as_handled()


func _auto_cast(generation: int) -> void:
	await get_tree().create_timer(0.24, false).timeout
	if not auto_pending or generation != _aim_generation or not drag_active:
		return
	var payload := _payload.duplicate()
	var target: Variant = automatic_target.call(payload.definition)
	if target is Vector2 and evaluate.call(payload.slot, payload.definition, target):
		cast_started.emit()
		var success: bool = play.call(payload.slot, payload.definition, target)
		cancel_drag()
		cast_finished.emit(success)
	else:
		cancel_drag()


func cancel_drag() -> void:
	_aim_generation += 1
	auto_pending = false
	var was_active := drag_active
	_payload.clear()
	drag_active = false
	if preview.is_valid():
		preview.call(null, Vector2.ZERO)
	if was_active:
		aim_changed.emit(-1)
