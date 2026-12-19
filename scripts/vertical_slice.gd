extends Node

const Battle := preload("res://scenes/vertical_slice_battle.tscn")
const Ledger := preload("res://scripts/stages/run_ledger.gd")

const PrototypeTheme := preload("res://scripts/ui/prototype_theme.gd")
const BestiaryView := preload("res://scripts/ui/bestiary_view.gd")
const GlobalView := preload("res://scripts/ui/global_mastery_view.gd")
const GlobalStore := preload("res://scripts/stages/global_mastery.gd")
const MasteryView := preload("res://scripts/ui/hero_mastery_view.gd")
const MasteryStore := preload("res://scripts/stages/hero_mastery.gd")
const Collection := preload("res://scripts/ui/collection_view.gd")
const WorldMap := preload("res://scripts/stages/world_map.gd")
var _selected_stage: StageDefinition
var _selected_title: String

var _battle: Node
var _screen: CanvasLayer
var _content: VBoxContainer
var _run_id: String
var _result: Dictionary
var _back_action: Callable
var _footer: HBoxContainer
var _page_transition: Tween

func _ready() -> void:
	_show_map()

func _show_map() -> void:
	_panel("MAP_TITLE")
	var world := WorldMap.new()
	world.permanent_max_energy = GlobalStore.snapshot()["energy"]
	world.completed = Ledger.totals()["completed"]
	world.stage_selected.connect(_select_stage)
	var layout := HBoxContainer.new()
	layout.add_theme_constant_override("separation", 20)
	layout.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_content.add_child(layout)
	layout.add_child(world)
	world.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var panel := PanelContainer.new()
	panel.custom_minimum_size.x = 300
	layout.add_child(panel)
	var details := VBoxContainer.new()
	details.add_theme_constant_override("separation", 16)
	panel.add_child(details)
	var heading := Label.new()
	heading.text = tr("MAP_DETAILS")
	heading.add_theme_font_size_override("font_size", 24)
	details.add_child(heading)
	world.detail = Label.new()
	world.detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	world.detail.text = tr("MAP_SELECT_HINT")
	world.detail.size_flags_vertical = Control.SIZE_EXPAND_FILL
	details.add_child(world.detail)
	world.enter = Button.new()
	world.enter.text = tr("MAP_PREPARE")
	world.enter.custom_minimum_size.y = 48
	world.enter.disabled = true
	world.enter.pressed.connect(world.confirm_selection)
	details.add_child(world.enter)
	world._inspect(0)
	var legend := Label.new()
	legend.text = tr("UI_MAP_LEGEND")
	_content.add_child(legend)

func _show_collection() -> void:
	_panel("COL_TITLE")
	var view := Collection.new()
	view.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_content.add_child(view)
	_back_action = _show_map

func _show_heroes() -> void:
	_panel("MASTERY_TITLE")
	var view := MasteryView.new()
	view.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_content.add_child(view)
	_back_action = _show_map

func _show_global() -> void:
	_panel("GM_TITLE")
	var view := GlobalView.new()
	view.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_content.add_child(view)
	_back_action = _show_map

func _show_bestiary() -> void:
	_panel("BX_TITLE")
	var view := BestiaryView.new()
	view.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_content.add_child(view)
	_back_action = _show_map

func _select_stage(definition: StageDefinition, title_key: String) -> void:
	_selected_stage = definition
	_selected_title = title_key
	_show_preparation()

func _panel(title_key: String) -> void:
	_back_action = Callable()
	if is_instance_valid(_screen):
		_screen.queue_free()
	_screen = CanvasLayer.new()
	_screen.layer = 20
	add_child(_screen)
	var background := ColorRect.new()
	background.color = Color("#101214")
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_screen.add_child(background)
	var margins := MarginContainer.new()
	background.add_child(margins)
	margins.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margins.theme = PrototypeTheme.build()
	for side in ["left", "right", "top", "bottom"]:
		margins.add_theme_constant_override("margin_" + side, 20)
	var shell := VBoxContainer.new()
	shell.add_theme_constant_override("separation", 10)
	margins.add_child(shell)
	var header := PanelContainer.new()
	shell.add_child(header)
	var nav := HBoxContainer.new()
	nav.add_theme_constant_override("separation", 8)
	header.add_child(nav)
	var brand := Label.new()
	brand.text = "ASHEN SOULS"
	brand.modulate = Color("#c7a76b")
	brand.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nav.add_child(brand)
	var map_tab := Button.new()
	map_tab.text = tr("MAP_TITLE")
	map_tab.toggle_mode = true
	map_tab.button_pressed = title_key == "MAP_TITLE"
	map_tab.disabled = title_key not in ["MAP_TITLE", "COL_TITLE", "MASTERY_TITLE", "GM_TITLE", "BX_TITLE"]
	map_tab.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	map_tab.pressed.connect(func() -> void:
		if title_key != "MAP_TITLE":
			_show_map()
		else:
			map_tab.set_pressed_no_signal(true))
	nav.add_child(map_tab)
	var collection_tab := Button.new()
	collection_tab.text = tr("COL_TITLE")
	collection_tab.toggle_mode = true
	collection_tab.button_pressed = title_key == "COL_TITLE"
	collection_tab.disabled = title_key not in ["MAP_TITLE", "COL_TITLE", "MASTERY_TITLE", "GM_TITLE", "BX_TITLE"]
	collection_tab.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	collection_tab.pressed.connect(func() -> void:
		if title_key != "COL_TITLE":
			_show_collection()
		else:
			collection_tab.set_pressed_no_signal(true))
	nav.add_child(collection_tab)
	var heroes_tab := Button.new()
	heroes_tab.text = tr("MASTERY_TITLE")
	heroes_tab.toggle_mode = true
	heroes_tab.button_pressed = title_key == "MASTERY_TITLE"
	heroes_tab.disabled = title_key not in ["MAP_TITLE", "COL_TITLE", "MASTERY_TITLE", "GM_TITLE", "BX_TITLE"]
	heroes_tab.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	heroes_tab.pressed.connect(func() -> void:
		if title_key != "MASTERY_TITLE":
			_show_heroes()
		else:
			heroes_tab.set_pressed_no_signal(true))
	nav.add_child(heroes_tab)
	var global_tab := Button.new()
	global_tab.text = tr("GM_TITLE")
	global_tab.toggle_mode = true
	global_tab.button_pressed = title_key == "GM_TITLE"
	global_tab.disabled = title_key not in ["MAP_TITLE", "COL_TITLE", "MASTERY_TITLE", "GM_TITLE", "BX_TITLE"]
	global_tab.pressed.connect(func() -> void:
		if title_key != "GM_TITLE":
			_show_global()
		else:
			global_tab.set_pressed_no_signal(true))
	nav.add_child(global_tab)
	var bestiary_tab := Button.new()
	bestiary_tab.text = tr("BX_TITLE")
	bestiary_tab.toggle_mode = true
	bestiary_tab.button_pressed = title_key == "BX_TITLE"
	bestiary_tab.disabled = title_key not in ["MAP_TITLE", "COL_TITLE", "MASTERY_TITLE", "GM_TITLE", "BX_TITLE"]
	bestiary_tab.pressed.connect(func() -> void:
		if title_key != "BX_TITLE":
			_show_bestiary()
		else:
			bestiary_tab.set_pressed_no_signal(true))
	nav.add_child(bestiary_tab)
	var title := Label.new()
	title.text = tr(title_key)
	title.add_theme_font_size_override("font_size", 26)
	shell.add_child(title)
	shell.add_child(HSeparator.new())
	var panel := PanelContainer.new()
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	shell.add_child(panel)
	_content = VBoxContainer.new()
	_content.add_theme_constant_override("separation", 14)
	panel.add_child(_content)
	_footer = HBoxContainer.new()
	_footer.alignment = BoxContainer.ALIGNMENT_END
	shell.add_child(_footer)
	if _page_transition != null and _page_transition.is_valid():
		_page_transition.kill()
	panel.modulate.a = 0.0
	_page_transition = panel.create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_page_transition.tween_property(panel, "modulate:a", 1.0, 0.24)

func _label(value: String, size := 20) -> void:
	var label := Label.new()
	label.text = value
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", size)
	_content.add_child(label)

func _button(key: String, action: Callable) -> void:
	var button := Button.new()
	button.text = tr(key)
	button.custom_minimum_size.y = 44
	button.pressed.connect(action)
	_footer.add_child(button)
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

func _show_preparation() -> void:
	_panel("SLICE_PREP")
	_label(tr(_selected_title) + " · " + tr("HERO_KNIGHT_NAME"))
	_label(tr("SLICE_RULES"))
	var totals := Ledger.totals()
	var kill_total := 0
	for count in totals["kills"].values():
		kill_total += int(count)
	_label(tr("SLICE_TOTALS") % [totals["victories"], kill_total])
	var balances: Dictionary = MasteryStore.snapshot()["balances"]
	for key in balances:
		_label("%s: %d" % [tr(HeroConfig.name_key(StringName(key))), balances[key]])
	_button("SLICE_START", _start)
	_button("MAP_BACK", _show_map)
	_back_action = _show_map

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and is_instance_valid(_screen) and _back_action.is_valid():
		get_viewport().set_input_as_handled()
		_back_action.call()

func _start() -> void:
	_back_action = Callable()
	_screen.queue_free()
	_screen = null
	_run_id = Crypto.new().generate_random_bytes(16).hex_encode()
	_battle = Battle.instantiate()
	_battle.set("stage", _selected_stage)
	_battle.connect("completed", _finish)
	add_child(_battle)

func _finish(result: Dictionary) -> void:
	_result = result
	_battle.queue_free()
	_battle = null
	_show_results()

func _show_results() -> void:
	var saved := Ledger.commit_run(_run_id, _result) == OK
	_panel("SLICE_VICTORY" if _result["won"] else "SLICE_DEFEAT")
	_label(tr("SLICE_TIME") % [floori(float(_result["seconds"]) / 60.0), int(_result["seconds"]) % 60])
	_label(tr("SLICE_WAVES") % [_result["waves"], _result["wave_total"]])
	_label(tr("SLICE_KILLS"))
	for key in _result["kills"]:
		_label("%s: %d" % [tr("SLICE_ENEMY_" + String(key).to_upper()), _result["kills"][key]])
	_label(tr("GM_REWARD") % int(_result.get("ashes", 0)))
	_label(tr("SLICE_SOULS"))
	if _result["souls"].is_empty():
		_label("0")
	else:
		for key in _result["souls"]:
			_label("%s: +%d" % [tr(HeroConfig.name_key(StringName(key))), _result["souls"][key]])
	if saved:
		_label(tr("SLICE_SAVED"))
		_button("MAP_BACK", _show_map)
	else:
		_label(tr("SLICE_SAVE_ERROR"))
		_button("SLICE_RETRY", _show_results)
