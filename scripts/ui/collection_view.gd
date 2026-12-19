extends HBoxContainer

const Classes := ["alchemist", "archer", "assassin", "barbarian", "bard", "cleric", "druid", "firemage", "guardian", "knight", "lancer", "mage", "necromancer", "paladin"]
const Ranks := ["I", "II", "III", "IV", "V"]
const Catalog := preload("res://scripts/cards/collection_catalog.gd")
const Ledger := preload("res://scripts/stages/run_ledger.gd")
var _completed: Dictionary = {}
var _class_buttons: Array[Button] = []
var _class_index := -1
var _grid: GridContainer
var _detail: AcceptDialog
var _filter: OptionButton

func _ready() -> void:
	_completed = Ledger.totals()["completed"]
	add_theme_constant_override("separation", 16)
	var left := VBoxContainer.new()
	left.custom_minimum_size.x = 200
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size.x = 220
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(left)
	var heading := Label.new()
	heading.text = tr("COL_CLASSES")
	left.add_child(heading)
	for i in range(-1, Classes.size()):
		var button := Button.new()
		button.text = tr("COL_ALL") if i == -1 else "%s   %d/5" % [tr(HeroConfig.name_key(StringName(Classes[i]))), Catalog.unlocked_rank(Classes[i], _completed)]
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.toggle_mode = true
		_class_buttons.append(button)
		button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		button.pressed.connect(_select_class.bind(i))
		left.add_child(button)
	var center := VBoxContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_child(center)
	_filter = OptionButton.new()
	for key in ["COL_ALL", "COL_UNLOCKED", "COL_LOCKED"]:
		_filter.add_item(tr(key))
	_filter.item_selected.connect(_filter_changed)
	center.add_child(_filter)
	var count := Label.new()
	var total := 0
	for hero_id in Classes:
		total += Catalog.unlocked_rank(hero_id, _completed)
	count.text = tr("COL_COUNT") % [total, 70]
	center.add_child(count)
	_grid = GridContainer.new()
	_grid.columns = 5
	_grid.add_theme_constant_override("h_separation", 12)
	_grid.add_theme_constant_override("v_separation", 12)
	var gallery := ScrollContainer.new()
	gallery.size_flags_vertical = Control.SIZE_EXPAND_FILL
	gallery.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	center.add_child(gallery)
	gallery.add_child(_grid)
	_detail = AcceptDialog.new()
	_detail.title = tr("COL_TITLE")
	add_child(_detail)
	_refresh()

func _select_class(index: int) -> void:
	_class_index = index
	_refresh()

func _filter_changed(_index: int) -> void:
	_refresh()

func _refresh() -> void:
	for child in _grid.get_children():
		_grid.remove_child(child)
		child.queue_free()
	for i in _class_buttons.size():
		_class_buttons[i].set_pressed_no_signal(i == _class_index + 1)
	for hero_index in Classes.size():
		if _class_index >= 0 and hero_index != _class_index:
			continue
		var hero_id: String = Classes[hero_index]
		var limit := Catalog.unlocked_rank(hero_id, _completed)
		for i in Ranks.size():
			if (_filter.selected == 1 and i >= limit) or (_filter.selected == 2 and i < limit):
				continue
			var button := Button.new()
			button.custom_minimum_size = Vector2(128, 188)
			button.add_theme_font_size_override("font_size", 14)
			var card := Catalog.definition(hero_id, i + 1)
			if i >= limit:
				button.text = "?\n\n" + tr("COL_LOCKED")
			elif card != null:
				button.text = str(card.cost) + "\n\n◇\n\n" + card.display_title()
			else:
				button.text = "◇\n\n" + tr(HeroConfig.name_key(StringName(hero_id))) + " " + Ranks[i]
			button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
			button.pressed.connect(_show_detail.bind(hero_index, i))
			_grid.add_child(button)

func _show_detail(hero_index: int, rank: int) -> void:
	var hero_id: String = Classes[hero_index]
	var unlocked := rank < Catalog.unlocked_rank(hero_id, _completed)
	if not unlocked:
		return
	var card := Catalog.definition(hero_id, rank + 1)
	_detail.dialog_text = tr(HeroConfig.name_key(StringName(hero_id))) + " · " + Ranks[rank] + "\n\n" + tr("COL_PENDING")
	if card != null:
		_detail.dialog_text = card.display_title() + "\n\n" + tr(card.description_key) + "\n\n" + tr("COL_REFERENCE")
	_detail.popup_centered(Vector2i(480, 260))
