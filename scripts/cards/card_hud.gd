class_name CardHud
extends CanvasLayer

signal choice_pressed(card: BattleCard)
signal replacement_pressed(slot: int)
signal selection_back

const HandButton := preload("res://scripts/cards/card_button.gd")
const DropSurface := preload("res://scripts/cards/card_drop_surface.gd")

@onready var energy_label: Label = $Energy/Stack/Count
@onready var essence_bar: ProgressBar = $Energy/Stack/Essence
@onready var hand_row: HBoxContainer = $Hand
@onready var selection: PanelContainer = $Selection
@onready var choice_label: Label = $Selection/Stack/Prompt
@onready var choice_row: HBoxContainer = $Selection/Stack/Options
@onready var back: Button = $Selection/Stack/Back
@onready var drop: DropSurface = $DropSurface

func _ready() -> void:
	back.pressed.connect(func() -> void: selection_back.emit())
	drop.find_card_at = _find_card_at


func _find_card_at(point: Vector2) -> Dictionary:
	for child in hand_row.get_children():
		var button := child as HandButton
		if button.drag_enabled and button.get_global_rect().has_point(point):
			return {"slot": button.slot, "definition": button.definition}
	return {}


func refresh(state: CardState, allow_cards: bool) -> void:
	energy_label.text = tr("CARD_ENERGY") % [state.energy, state.config.energy_limit]
	essence_bar.max_value = state.config.essence_per_energy
	essence_bar.value = essence_bar.max_value if state.energy == state.config.energy_limit else state.essence
	if hand_row.get_child_count() != state.hand.size():
		_clear(hand_row)
		for slot in state.hand.size():
			var button := HandButton.new()
			button.slot = slot
			button.custom_minimum_size = Vector2(152, 44)
			hand_row.add_child(button)
	for slot in state.hand.size():
		var button := hand_row.get_child(slot) as HandButton
		var card := state.hand[slot]
		button.definition = card
		button.text = _caption(card)
		button.tooltip_text = tr(card.description_key)
		button.drag_enabled = allow_cards and state.energy >= card.cost
		button.disabled = not button.drag_enabled


func offer(choices: Array[BattleCard]) -> void:
	drop.cancel_drag()
	_clear(choice_row)
	selection.show()
	back.hide()
	choice_label.text = "CARD_CHOOSE"
	for card in choices:
		var button := _option(_caption(card), tr(card.description_key))
		button.pressed.connect(func() -> void: choice_pressed.emit(card))


func replace(hand: Array[BattleCard], card: BattleCard) -> void:
	_clear(choice_row)
	back.show()
	choice_label.text = tr("CARD_REPLACE") % tr(card.title_key)
	for slot in hand.size():
		var button := _option(_caption(hand[slot]), tr(hand[slot].description_key))
		button.pressed.connect(func() -> void: replacement_pressed.emit(slot))


func close_offer() -> void:
	selection.hide()
	_clear(choice_row)


func _caption(card: BattleCard) -> String:
	return tr("CARD_COST") % [tr(card.title_key), card.cost]


func _option(caption: String, hint: String) -> Button:
	var button := Button.new()
	button.custom_minimum_size = Vector2(150, 50)
	button.text = caption
	button.tooltip_text = hint
	choice_row.add_child(button)
	return button


func _clear(container: Container) -> void:
	for control in container.get_children():
		container.remove_child(control)
		control.queue_free()
