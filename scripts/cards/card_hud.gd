class_name CardHud
extends CanvasLayer

signal choice_pressed(card: BattleCard)
signal replacement_pressed(slot: int)
signal selection_back

const CardView := preload("res://scripts/cards/card_button.gd")
const DropSurface := preload("res://scripts/cards/card_drop_surface.gd")
const Style: SoulCardStyle = preload("res://data/ui/soul_card_style.tres")

@onready var energy_label: Label = $Energy/Stack/Count
@onready var essence_bar: ProgressBar = $Energy/Stack/Essence
@onready var hand_row: HBoxContainer = $Hand
@onready var scrim: ColorRect = $Scrim
@onready var selection: PanelContainer = $Selection
@onready var choice_label: Label = $Selection/Stack/Prompt
@onready var choice_row: HBoxContainer = $Selection/Stack/Options
@onready var back: Button = $Selection/Stack/Back
@onready var drop: DropSurface = $DropSurface

var _motion: Tween
var _energy_count := 0
var _energy_capacity := 0
@onready var _energy_pips: Control = $Energy/Stack/Pips


func _ready() -> void:
	_energy_pips.draw.connect(_draw_energy_pips)
	_energy_pips.resized.connect(_energy_pips.queue_redraw)
	back.pressed.connect(func() -> void: selection_back.emit())
	drop.find_card_at = _find_card_at
	choice_row.add_theme_constant_override("separation", int(Style.spacing))


func _find_card_at(point: Vector2) -> Dictionary:
	for child in hand_row.get_children():
		var button := child as CardView
		if button.drag_enabled and button.get_global_rect().has_point(point):
			return {"slot": button.slot, "definition": button.definition}
	return {}


func refresh(state: CardState, allow_cards: bool) -> void:
	energy_label.text = tr("HUD_ENERGY")
	if _energy_count != state.energy or _energy_capacity != state.config.energy_limit:
		_energy_count = state.energy
		_energy_capacity = state.config.energy_limit
		_energy_pips.queue_redraw()
	if state.first_card_free:
		energy_label.text += "\n" + tr("RELIC_FREE_READY")
	essence_bar.max_value = state.config.essence_per_energy
	essence_bar.value = essence_bar.max_value if state.energy == state.config.energy_limit else float(state.essence)
	if hand_row.get_child_count() != state.hand.size():
		_clear(hand_row)
		for slot in state.hand.size():
			var button := _make_card(hand_row, true)
			button.slot = slot
	for slot in state.hand.size():
		var button := hand_row.get_child(slot) as CardView
		var card := state.hand[slot]
		button.set_card(card)
		button.drag_enabled = allow_cards and state.can_pay(slot, card)
		button.disabled = not button.drag_enabled
		button.modulate.a = 1.0 if button.drag_enabled else 0.68


func _draw_energy_pips() -> void:
	var spacing := minf(18.0, _energy_pips.size.x / maxi(1, _energy_capacity))
	var radius := minf(6.0, spacing * 0.36)
	for index in _energy_capacity:
		var center := Vector2(_energy_pips.size.x - (float(_energy_capacity - index) - 0.5) * spacing, 8.0)
		_energy_pips.draw_circle(center, radius, Color("#348cde") if index < _energy_count else Color("#172b40"))
		_energy_pips.draw_arc(center, radius, 0.0, TAU, 24, Color("#78baff"), 1.0, true)


func offer(choices: Array[BattleCard]) -> void:
	drop.cancel_drag()
	_open("CARD_CHOOSE")
	back.hide()
	for card in choices:
		var view := _make_card(choice_row, false)
		view.set_card(card)
		view.disabled = true
		view.pressed.connect(_select.bind(view, func() -> void: choice_pressed.emit(card)))
	_reveal()


func replace(hand: Array[BattleCard], card: BattleCard) -> void:
	_open(tr("CARD_REPLACE") % card.display_title())
	back.show()
	for slot in hand.size():
		var view := _make_card(choice_row, false)
		view.set_card(hand[slot])
		view.disabled = true
		view.pressed.connect(_select.bind(view, func() -> void: replacement_pressed.emit(slot)))
	_reveal()


func close_offer() -> void:
	_stop_motion()
	scrim.hide()
	selection.hide()
	_clear(choice_row)


func _open(prompt: String) -> void:
	_stop_motion()
	_clear(choice_row)
	choice_label.text = prompt
	choice_label.show()
	selection.show()
	scrim.show()
	scrim.color.a = Style.overlay_opacity


func _reveal() -> void:
	_motion = create_tween().set_parallel().set_trans(Style.flip_curve as Tween.TransitionType)
	var half := Style.flip_duration * 0.5
	for index in choice_row.get_child_count():
		var view := choice_row.get_child(index) as CardView
		var delay := Style.entry_duration + index * Style.entry_stagger
		view.visual.modulate.a = 0.0
		_motion.tween_property(view.visual, "modulate:a", 1.0, Style.entry_duration).set_delay(index * Style.entry_stagger)
		_motion.tween_property(view.visual, "scale:x", 0.0, half).set_delay(delay)
		_motion.tween_callback(view.show_front.bind(true)).set_delay(delay + half)
		_motion.tween_property(view.visual, "scale:x", 1.0, half).set_delay(delay + half).from(0.0)
		_motion.tween_callback(_enable.bind(view)).set_delay(delay + Style.flip_duration)


func _enable(view: CardView) -> void:
	view.disabled = false


func _select(selected: CardView, resolved: Callable) -> void:
	if selected.disabled:
		return
	_stop_motion()
	back.hide()
	_motion = create_tween().set_parallel().set_trans(Style.interaction_curve as Tween.TransitionType)
	for child in choice_row.get_children():
		var view := child as CardView
		view.disabled = true
		view.stop_highlight()
		if view == selected:
			view.z_index = 2
			var center_x := choice_row.get_global_rect().get_center().x - view.get_global_rect().get_center().x
			_motion.tween_property(view.visual, "position", Vector2(center_x, 0), Style.selection_duration)
			_motion.tween_property(view.visual, "scale", Vector2.ONE * Style.selection_scale, Style.selection_duration)
			_motion.tween_property(view.glow, "modulate:a", 1.0, Style.selection_duration)
		else:
			_motion.tween_property(view.visual, "position:y", 230.0, Style.rejected_exit).set_trans(
				Style.exit_curve as Tween.TransitionType)
			_motion.tween_property(view.visual, "modulate:a", 0.0, Style.rejected_exit)
	if DisplayServer.get_name() != "headless":
		_motion.chain().tween_callback(selected.burn)
		_motion.chain().tween_interval(Style.burn_duration)
	_motion.chain().tween_callback(resolved)


func _stop_motion() -> void:
	if _motion != null and _motion.is_valid():
		_motion.kill()


func _make_card(row: HBoxContainer, compact: bool) -> CardView:
	var view := CardView.new()
	row.add_child(view)
	view.build(compact)
	return view


func _clear(container: Container) -> void:
	for control in container.get_children():
		container.remove_child(control)
		control.queue_free()
