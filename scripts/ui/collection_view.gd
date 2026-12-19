extends HBoxContainer

const Classes := ["alchemist", "archer", "assassin", "barbarian", "bard", "cleric", "druid", "firemage", "guardian", "knight", "lancer", "mage", "necromancer", "paladin"]
const Ranks := ["I", "II", "III", "IV", "V"]
const Reference := preload("res://data/cards/test_loadout.tres")
var _class_index := 9
var _rank := 0
var _grid: GridContainer
var _detail: Label
var _filter: OptionButton

func _ready() -> void:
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
	for i in Classes.size():
		var button := Button.new()
		button.text = tr(HeroConfig.name_key(StringName(Classes[i])))
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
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
	count.text = tr("COL_COUNT") % [14, 70]
	center.add_child(count)
	_grid = GridContainer.new()
	_grid.columns = 3
	_grid.add_theme_constant_override("h_separation", 12)
	_grid.add_theme_constant_override("v_separation", 12)
	center.add_child(_grid)
	var panel := PanelContainer.new()
	panel.custom_minimum_size.x = 280
	add_child(panel)
	_detail = Label.new()
	_detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_detail.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	panel.add_child(_detail)
	_refresh()

func _select_class(index: int) -> void:
	_class_index = index
	_rank = 0
	_refresh()

func _filter_changed(_index: int) -> void:
	_refresh()

func _refresh() -> void:
	for child in _grid.get_children():
		_grid.remove_child(child)
		child.queue_free()
	for i in Ranks.size():
		if (_filter.selected == 1 and i != 0) or (_filter.selected == 2 and i == 0):
			continue
		var button := Button.new()
		button.custom_minimum_size = Vector2(140, 150)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.text = Ranks[i] + "\n" + tr("COL_UNLOCKED" if i == 0 else "COL_LOCKED")
		button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		button.toggle_mode = true
		button.button_pressed = i == _rank
		button.pressed.connect(_select_rank.bind(i))
		_grid.add_child(button)
	_show_detail()

func _select_rank(index: int) -> void:
	_rank = index
	_refresh()

func _show_detail() -> void:
	_detail.text = tr(HeroConfig.name_key(StringName(Classes[_class_index]))) + " · " + Ranks[_rank] + "\n\n"
	_detail.text += tr("COL_UNLOCKED" if _rank == 0 else "COL_LOCKED") + "\n\n"
	_detail.text += tr("COL_PENDING")
	if Classes[_class_index] == "knight" and _rank == 0:
		var card: BattleCard = Reference.pool[0]
		_detail.text = card.display_title() + "\n\n" + tr(card.description_key) + "\n\n" + tr("COL_REFERENCE")
