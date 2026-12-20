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
@onready var hand_row: Control = $Hand
@onready var scrim: ColorRect = $Scrim
@onready var selection: PanelContainer = $Selection
@onready var choice_label: Label = $Selection/Stack/Prompt
@onready var choice_row: HBoxContainer = $Selection/Stack/Options
@onready var back: Button = $Selection/Stack/Back
@onready var drop: DropSurface = $DropSurface

var _motion: Tween
var _aim_prompt: Label
var _aim_cancel: Label
var _burn_view: CardView
var _reward_origin := Transform2D.IDENTITY
var _reward_slot := -1
var _hovered_hand: CardView
var _aimed_hand: CardView
var _cursor_owned := false
var _hand_viewport_width := 0.0
var _energy_count := 0
var _energy_capacity := 0
@onready var _energy_pips: Control = $Energy/Stack/Pips


func _ready() -> void:
	_create_aim_prompt()
	_energy_pips.draw.connect(_draw_energy_pips)
	_energy_pips.resized.connect(_energy_pips.queue_redraw)
	back.pressed.connect(func() -> void: selection_back.emit())
	drop.find_card_at = _find_card_at
	drop.blocks_target = func(point: Vector2) -> bool: return _hand_at(point) != null or $Energy.get_global_rect().has_point(point) or get_viewport().gui_get_hovered_control() != null
	drop.aim_changed.connect(_aim_changed)
	drop.cast_started.connect(_capture_cast)
	drop.cast_finished.connect(_finish_cast)
	choice_row.add_theme_constant_override("separation", int(Style.spacing))


func _hand_at(point: Vector2) -> CardView:
	if not visible or selection.visible:
		return null
	if is_instance_valid(_hovered_hand) and _hovered_hand.hand_contains(point):
		return _hovered_hand
	for index in range(hand_row.get_child_count() - 1, -1, -1):
		var button := hand_row.get_child(index) as CardView
		if button.hand_contains(point):
			return button
	return null


func _find_card_at(point: Vector2) -> Dictionary:
	var button := _hand_at(point)
	if button != null and button.drag_enabled:
		return {"slot": button.slot, "definition": button.definition}
	return {}


func _capture_cast() -> void:
	if not is_instance_valid(_aimed_hand) or DisplayServer.get_name() == "headless":
		return
	var source := _aimed_hand
	var pose := source.visual.get_global_transform_with_canvas()
	_burn_view = CardView.new()
	add_child(_burn_view)
	_burn_view.build_hand()
	_burn_view.set_card(source.definition)
	_burn_view.aim_pose(_hand_viewport_width, true)
	_burn_view.visual.scale = pose.get_scale()
	_burn_view.visual.rotation = pose.get_rotation()
	_burn_view.position = pose.origin - _burn_view.visual.position - _burn_view.visual.pivot_offset + pose.basis_xform(_burn_view.visual.pivot_offset)
	_burn_view.hide()


func _finish_cast(success: bool) -> void:
	if not is_instance_valid(_burn_view):
		return
	var view := _burn_view
	_burn_view = null
	if not success:
		view.queue_free()
		return
	view.show()
	view.burn()
	var cleanup := create_tween()
	cleanup.tween_interval(Style.burn_duration + 0.1)
	cleanup.tween_callback(view.queue_free)


func _aim_changed(slot: int) -> void:
	_aim_prompt.hide()
	_aim_cancel.hide()
	if is_instance_valid(_aimed_hand):
		_aimed_hand.hand_pose(false)
	_aimed_hand = null
	if slot >= 0 and slot < hand_row.get_child_count():
		_aimed_hand = hand_row.get_child(slot) as CardView
		if is_instance_valid(_hovered_hand) and _hovered_hand != _aimed_hand:
			_hovered_hand.hand_pose(false)
		_hovered_hand = null
		_aimed_hand.aim_pose(_hand_viewport_width)
		if drop.auto_pending:
			return
		_aim_prompt.text = _target_instruction(_aimed_hand.definition)
		_aim_cancel.text = tr("CARD_AIM_CANCEL")
		_aim_prompt.show()
		_aim_cancel.show()


func _create_aim_prompt() -> void:
	for index in 2:
		var label := Label.new()
		add_child(label)
		label.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
		label.offset_left = 12.0
		label.offset_right = -12.0
		label.offset_top = 54.0 if index == 0 else 80.0
		label.offset_bottom = label.offset_top + 24.0
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		label.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		label.add_theme_font_override("font", preload("res://assets/runtime/ui/fonts/NotoSans.ttf"))
		label.add_theme_font_size_override("font_size", 18 if index == 0 else 12)
		label.add_theme_color_override("font_color", Color("#f1eee5") if index == 0 else Color("#aebbb4"))
		label.add_theme_color_override("font_shadow_color", Color.TRANSPARENT)
		label.hide()
		if index == 0:
			_aim_prompt = label
		else:
			_aim_cancel = label


func _target_instruction(card: BattleCard) -> String:
	if card is FieldCard:
		return tr("CARD_AIM_AREA")
	if card is CompositionCard:
		match card.action:
			CompositionCard.Action.RECRUIT:
				return tr("CARD_AIM_RECRUIT")
			CompositionCard.Action.REVIVE:
				return tr("CARD_AIM_REVIVE")
			CompositionCard.Action.UPGRADE:
				return tr("CARD_AIM_UPGRADE") % tr(HeroConfig.name_key(card.hero_class.id))
	match card.target:
		BattleCard.Target.HERO:
			return tr("CARD_AIM_HERO")
		BattleCard.Target.TOWER:
			return tr("CARD_AIM_TOWER")
	return tr("CARD_AIM_AREA")


func _exit_tree() -> void:
	if _cursor_owned:
		Input.set_default_cursor_shape(Input.CURSOR_ARROW)


func _process(_delta: float) -> void:
	var width := get_viewport().get_visible_rect().size.x
	if width != _hand_viewport_width:
		_layout_hand()
	var next: CardView
	if not drop.drag_active:
		next = _hand_at(hand_row.get_global_mouse_position())
	if next != _hovered_hand:
		if is_instance_valid(_hovered_hand):
			_hovered_hand.hand_pose(false)
		_hovered_hand = next
		if is_instance_valid(next):
			next.hand_pose(true)
	var cursor_active := drop.drag_active or is_instance_valid(next)
	if cursor_active:
		Input.set_default_cursor_shape(Input.CURSOR_ARROW if drop.auto_pending else (Input.CURSOR_CROSS if drop.drag_active else Input.CURSOR_POINTING_HAND))
	elif _cursor_owned:
		Input.set_default_cursor_shape(Input.CURSOR_ARROW)
	_cursor_owned = cursor_active


func _layout_hand(animate := false) -> void:
	_hand_viewport_width = get_viewport().get_visible_rect().size.x
	var count := hand_row.get_child_count()
	var card_size := Style.face_size() * 0.55
	var spacing := minf(card_size.x * 0.85, maxf(20.0, (_hand_viewport_width * 0.65 - card_size.x) / maxi(1, count - 1)))
	for index in count:
		var button := hand_row.get_child(index) as CardView
		var relative := float(index) - float(count - 1) * 0.5
		var normalized := relative / maxf(1.0, float(count - 1) * 0.5)
		button.hand_angle = deg_to_rad(normalized * 9.0)
		button.hand_home = Vector2(relative * spacing - card_size.x * 0.5, -card_size.y * 0.67 + normalized * normalized * 12.0)
		if button == _aimed_hand:
			button.aim_pose(_hand_viewport_width, true)
		else:
			button.hand_pose(button == _hovered_hand, not animate)


func refresh(state: CardState, allow_cards: bool) -> void:
	energy_label.text = "%s  ∞" % tr("HUD_ENERGY") if state.energy_unlimited else tr("HUD_ENERGY")
	if _energy_count != state.energy or _energy_capacity != state.config.energy_limit:
		_energy_count = state.energy
		_energy_capacity = state.config.energy_limit
		_energy_pips.queue_redraw()
	essence_bar.max_value = state.config.essence_per_energy
	essence_bar.value = essence_bar.max_value if state.energy == state.config.energy_limit else float(state.essence)
	if hand_row.get_child_count() != state.hand.size():
		drop.cancel_drag()
		_hovered_hand = null
		var previous_count := hand_row.get_child_count()
		if previous_count > state.hand.size():
			_clear(hand_row)
			previous_count = 0
		for slot in range(previous_count, state.hand.size()):
			var button := CardView.new()
			hand_row.add_child(button)
			button.build_hand()
			button.slot = slot
		_layout_hand(_reward_slot >= 0)
	for slot in state.hand.size():
		var button := hand_row.get_child(slot) as CardView
		var card := state.hand[slot]
		if button == _aimed_hand and (button.definition != card or not allow_cards or not state.can_pay(slot, card)):
			drop.cancel_drag()
		button.set_card(card)
		button.drag_enabled = allow_cards and state.can_pay(slot, card)
		button.disabled = not button.drag_enabled
		button.modulate.a = 1.0 if button.drag_enabled or button == _hovered_hand else 0.68

	if _reward_slot >= 0 and _reward_slot < hand_row.get_child_count():
		var incoming := hand_row.get_child(_reward_slot) as CardView
		_reward_slot = -1
		incoming.stop_highlight()
		var local_pose := hand_row.get_global_transform_with_canvas().affine_inverse() * _reward_origin
		incoming.visual.scale = local_pose.get_scale()
		incoming.visual.rotation = local_pose.get_rotation()
		incoming.position = local_pose.origin - incoming.visual.position - incoming.visual.pivot_offset + local_pose.basis_xform(incoming.visual.pivot_offset)
		incoming.hand_pose(false)
		incoming.z_index = 55
		var settle := create_tween()
		settle.tween_interval(0.19)
		settle.tween_callback(func() -> void:
			if is_instance_valid(incoming) and incoming != _hovered_hand and incoming != _aimed_hand:
				incoming.z_index = incoming.slot)


func prepare_reward(slot: int) -> void:
	_reward_slot = slot


func _draw_energy_pips() -> void:
	var spacing := minf(18.0, _energy_pips.size.x / maxi(1, _energy_capacity))
	var radius := minf(6.0, spacing * 0.36)
	for index in _energy_capacity:
		var center := Vector2((float(index) + 0.5) * spacing, 8.0)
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
		view.pressed.connect(_select.bind(view, func() -> void: choice_pressed.emit(card), false))
	_reveal()


func replace(hand: Array[BattleCard], card: BattleCard) -> void:
	_open(tr("CARD_REPLACE") % card.display_title())
	back.show()
	for slot in hand.size():
		var view := _make_card(choice_row, false)
		view.set_card(hand[slot])
		view.disabled = true
		view.pressed.connect(_select.bind(view, func() -> void: replacement_pressed.emit(slot), true))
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


func _select(selected: CardView, resolved: Callable, replacing: bool) -> void:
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
			view.glow.modulate.a = 0.0
			if not replacing:
				_reward_origin = view.visual.get_global_transform_with_canvas()
		else:
			_motion.tween_property(view.visual, "position:y", 230.0, Style.rejected_exit).set_trans(
				Style.exit_curve as Tween.TransitionType)
			_motion.tween_property(view.visual, "modulate:a", 0.0, Style.rejected_exit)
	_motion.chain().tween_callback(resolved)


func _stop_motion() -> void:
	if _motion != null and _motion.is_valid():
		_motion.kill()


func _make_card(row: HBoxContainer, compact: bool) -> CardView:
	var view := CardView.new()
	row.add_child(view)
	view.build(compact)
	return view


func _clear(container: Control) -> void:
	for control in container.get_children():
		container.remove_child(control)
		control.queue_free()
