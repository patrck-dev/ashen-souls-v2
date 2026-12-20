extends HBoxContainer

const Ranks := ["I", "II", "III", "IV", "V"]
const Catalog := preload("res://scripts/cards/collection_catalog.gd")
const Ledger := preload("res://scripts/stages/run_ledger.gd")
const View := preload("res://scripts/cards/card_button.gd")
const Back := preload("res://assets/runtime/cards/card_back.png")

var refined_visual := false
var new_cards: Dictionary[StringName, bool] = {}
var _completed: Dictionary = {}
var _class_buttons: Array[Button] = []
var _class_index := -1
var _grid: GridContainer
var _card_modal: CanvasLayer
var _previous_focus: Control
var _discovery_filter: OptionButton
var _cost_filter: OptionButton
var _type_filter: OptionButton
var _debug_status: Label
var _inspect_all := false


func _ready() -> void:
	_completed = Ledger.totals()["completed"]
	add_theme_constant_override("separation", 16)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size.x = 190 if refined_visual else 220
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	if refined_visual:
		var sidebar := PanelContainer.new()
		sidebar.theme_type_variation = &"ListingPanel"
		add_child(sidebar)
		sidebar.add_child(scroll)
	else:
		add_child(scroll)
	var left := VBoxContainer.new()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(left)
	if refined_visual:
		left.add_theme_constant_override("separation", 3)
	var heading := Label.new()
	heading.text = tr("COL_CLASSES")
	left.add_child(heading)
	for index in range(-1, Catalog.Classes.size()):
		var button := Button.new()
		if index == -1:
			button.text = tr("COL_ALL")
		else:
			var hero_id: String = Catalog.Classes[index]
			button.text = "%s   %d/5" % [tr(HeroConfig.name_key(StringName(hero_id))),
				Catalog.unlocked_rank(hero_id, _completed)]
		if refined_visual:
			button.theme_type_variation = &"CollectionRow"
			button.add_theme_font_size_override("font_size", 14)
			button.custom_minimum_size.y = 30
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.toggle_mode = true
		button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		button.pressed.connect(_select_class.bind(index))
		_class_buttons.append(button)
		left.add_child(button)
	var center := VBoxContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_child(center)
	var filters := HBoxContainer.new()
	center.add_child(filters)
	if refined_visual:
		filters.add_theme_constant_override("separation", 8)
	_discovery_filter = _filter(filters, ["COL_ALL", "COL_UNLOCKED", "COL_LOCKED"])
	_type_filter = _filter(filters, ["THEME_ANY_TYPE", "THEME_OFFENSE", "THEME_SUPPORT"])
	_cost_filter = _filter(filters, ["THEME_ANY_COST"])
	var costs: Array[int] = []
	for card in Catalog.Definitions.field_cards:
		if not costs.has(card.cost):
			costs.append(card.cost)
	costs.sort()
	for energy in costs:
		_cost_filter.add_item(tr("CARD_ENERGY_COST") % energy, energy)
	var count := Label.new()
	var total := 0
	for hero_id in Catalog.Classes:
		total += Catalog.unlocked_rank(hero_id, _completed)
	count.text = tr("COL_COUNT") % [total, Catalog.Definitions.field_cards.size()]
	if refined_visual:
		count.add_theme_font_size_override("font_size", 14)
	var summary := HBoxContainer.new()
	summary.add_theme_constant_override("separation", 12)
	center.add_child(summary)
	summary.add_child(count)
	_debug_status = Label.new()
	_debug_status.text = tr("COL_DEBUG_ALL")
	_debug_status.add_theme_font_size_override("font_size", 14)
	_debug_status.hide()
	summary.add_child(_debug_status)
	_grid = GridContainer.new()
	_grid.columns = Ranks.size()
	_grid.add_theme_constant_override("h_separation", 12)
	_grid.add_theme_constant_override("v_separation", 12)
	var gallery := ScrollContainer.new()
	gallery.size_flags_vertical = Control.SIZE_EXPAND_FILL
	gallery.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	center.add_child(gallery)
	gallery.add_child(_grid)
	if refined_visual:
		_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_refresh()


func _filter(parent: HBoxContainer, keys: Array) -> OptionButton:
	var filter := OptionButton.new()
	if refined_visual:
		filter.add_theme_font_size_override("font_size", 14)
		filter.custom_minimum_size.y = 36
	for key in keys:
		filter.add_item(tr(key))
	filter.item_selected.connect(func(_index: int) -> void: _refresh())
	parent.add_child(filter)
	if refined_visual:
		filter.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return filter


func _select_class(index: int) -> void:
	_class_index = index
	_refresh()


func _matches(card: BattleCard, unlocked: bool) -> bool:
	if _discovery_filter.selected == 1 and not unlocked or _discovery_filter.selected == 2 and unlocked:
		return false
	if _type_filter.selected != 0:
		if not (unlocked or _inspect_all) or card.is_offensive() != (_type_filter.selected == 1):
			return false
	if _cost_filter.selected != 0:
		if not (unlocked or _inspect_all) or card.cost != _cost_filter.get_selected_id():
			return false
	return true


func _refresh() -> void:
	for child in _grid.get_children():
		_grid.remove_child(child)
		child.queue_free()
	for index in _class_buttons.size():
		_class_buttons[index].set_pressed_no_signal(index == _class_index + 1)
	for index in Catalog.Classes.size():
		if _class_index >= 0 and index != _class_index:
			continue
		var hero_id: String = Catalog.Classes[index]
		var limit := Catalog.unlocked_rank(hero_id, _completed)
		for rank in range(1, Ranks.size() + 1):
			var card := Catalog.field_definition(hero_id, rank)
			var unlocked := rank <= limit
			if _matches(card, unlocked):
				_add_card(card, unlocked or _inspect_all)


func _add_card(card: BattleCard, unlocked: bool) -> void:
	var tile := VBoxContainer.new()
	if refined_visual:
		tile.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tile.alignment = BoxContainer.ALIGNMENT_CENTER
	_grid.add_child(tile)
	var label := Label.new()
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 13)
	label.text = "%s · %s" % [tr(HeroConfig.name_key(card.hero_id)), Ranks[card.rank - 1]]
	tile.add_child(label)
	if not unlocked:
		var card_back := TextureRect.new()
		card_back.custom_minimum_size = View.Style.face_size() * 0.39
		if refined_visual:
			card_back.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		card_back.texture = Back
		card_back.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		card_back.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		card_back.tooltip_text = tr("COL_LOCKED")
		tile.add_child(card_back)
		return
	var view := View.new()
	tile.add_child(view)
	view.build(true, 0.39, refined_visual)
	if refined_visual:
		view.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	view.set_card(card)
	var marker := Label.new()
	marker.text = "THEME_NEW"
	marker.mouse_filter = Control.MOUSE_FILTER_IGNORE
	marker.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	marker.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	marker.offset_left = 24
	marker.offset_right = -7
	marker.offset_top = 3
	marker.add_theme_color_override("font_color", Color("#ffd172"))
	marker.add_theme_color_override("font_outline_color", Color("#151216"))
	marker.add_theme_constant_override("outline_size", 5)
	view.add_child(marker)
	marker.visible = new_cards.has(card.id)
	view.pressed.connect(func() -> void:
		new_cards.erase(card.id)
		marker.hide()
		_show_detail(card))


func _show_detail(card: BattleCard) -> void:
	if is_instance_valid(_card_modal):
		return
	_previous_focus = get_viewport().gui_get_focus_owner()
	_card_modal = CanvasLayer.new()
	_card_modal.layer = 90
	add_child(_card_modal)
	var shade := ColorRect.new()
	shade.color = Color(0, 0, 0, 0.72)
	shade.mouse_filter = Control.MOUSE_FILTER_STOP
	_card_modal.add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var center := CenterContainer.new()
	shade.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var panel := PanelContainer.new()
	panel.theme = preload("res://resources/ui/ashen_theme.tres")
	panel.theme_type_variation = &"ModalPanel"
	panel.custom_minimum_size.x = 560
	center.add_child(panel)
	var body := VBoxContainer.new()
	body.add_theme_constant_override("separation", 16)
	panel.add_child(body)
	var title := Label.new()
	title.text = card.display_title()
	title.add_theme_font_size_override("font_size", 20)
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.add_child(title)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	body.add_child(row)
	var preview := View.new()
	row.add_child(preview)
	preview.build(true, 0.45, true)
	preview.set_card(card)
	preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
	preview.focus_mode = Control.FOCUS_NONE
	preview.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	var info := VBoxContainer.new()
	info.custom_minimum_size.x = 300
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.add_theme_constant_override("separation", 10)
	row.add_child(info)
	var details := Label.new()
	details.text = "%s · %s\n%s" % [tr(HeroConfig.name_key(card.hero_id)),
		tr("THEME_RANK") % Ranks[card.rank - 1],
		tr("THEME_OFFENSE") if card.is_offensive() else tr("THEME_SUPPORT")]
	details.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.add_child(details)
	var description := Label.new()
	description.text = card.display_description()
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.add_child(description)
	var close := Button.new()
	close.text = tr("COL_CLOSE")
	close.custom_minimum_size = Vector2(110, 36)
	close.size_flags_horizontal = Control.SIZE_SHRINK_END
	close.pressed.connect(_close_card_modal)
	body.add_child(close)
	close.focus_neighbor_left = NodePath(".")
	close.focus_neighbor_right = NodePath(".")
	close.focus_neighbor_top = NodePath(".")
	close.focus_neighbor_bottom = NodePath(".")
	close.focus_next = NodePath(".")
	close.focus_previous = NodePath(".")
	close.focus_mode = Control.FOCUS_NONE
	if is_instance_valid(_previous_focus):
		_previous_focus.release_focus()


func _input(event: InputEvent) -> void:
	if (OS.has_feature("editor") and is_visible_in_tree() and event is InputEventKey
			and event.keycode == KEY_K and event.ctrl_pressed and event.alt_pressed
			and not event.shift_pressed and not event.meta_pressed):
		get_viewport().set_input_as_handled()
		if event.pressed and not event.echo:
			_close_card_modal()
			_inspect_all = not _inspect_all
			_debug_status.visible = _inspect_all
			if _inspect_all:
				_class_index = -1
				_discovery_filter.select(0)
				_type_filter.select(0)
				_cost_filter.select(0)
			_refresh()
		return
	if is_instance_valid(_card_modal) and event is InputEventKey and event.keycode != KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		return
	if is_instance_valid(_card_modal) and event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		_close_card_modal()


func _close_card_modal() -> void:
	if not is_instance_valid(_card_modal):
		return
	_card_modal.queue_free()
	_card_modal = null
	if is_instance_valid(_previous_focus):
		_previous_focus.grab_focus()
	_previous_focus = null
