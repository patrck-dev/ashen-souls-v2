extends Node

const RelicStore := preload("res://scripts/stages/relic_store.gd")
const HeroChoices: Array[HeroConfig] = [preload("res://data/heroes/alchemist.tres"), preload("res://data/heroes/archer.tres"), preload("res://data/heroes/assassin.tres"), preload("res://data/heroes/barbarian.tres"), preload("res://data/heroes/bard.tres"), preload("res://data/heroes/cleric.tres"), preload("res://data/heroes/druid.tres"), preload("res://data/heroes/firemage.tres"), preload("res://data/heroes/guardian.tres"), preload("res://data/heroes/knight.tres"), preload("res://data/heroes/lancer.tres"), preload("res://data/heroes/mage.tres"), preload("res://data/heroes/necromancer.tres"), preload("res://data/heroes/paladin.tres")]
var _protagonist: HeroConfig = HeroChoices[9]
const Battle := preload("res://scenes/vertical_slice_battle.tscn")
const LabScene := preload("res://scenes/hero_lab.tscn")
const Ledger := preload("res://scripts/stages/run_ledger.gd")

const PrototypeTheme := preload("res://scripts/ui/prototype_theme.gd")
const BestiaryView := preload("res://scripts/ui/bestiary_view.gd")
const GlobalView := preload("res://scripts/ui/global_mastery_view.gd")
const GlobalStore := preload("res://scripts/stages/global_mastery.gd")
const MasteryView := preload("res://scripts/ui/hero_mastery_view.gd")
const MasteryStore := preload("res://scripts/stages/hero_mastery.gd")
const Collection := preload("res://scripts/ui/collection_view.gd")
const ThemeCards := preload("res://scripts/cards/collection_catalog.gd")
const AppShell := preload("res://scenes/ui/shell/app_shell.tscn")
const WorldMap := preload("res://scripts/stages/world_map.gd")
var _selected_stage: StageDefinition
var _selected_title: String
var _new_relic := false
var _new_cards: Dictionary[StringName, bool] = {}

var _battle: Node
var _screen: CanvasLayer
var _content: VBoxContainer
var _run_id: String
var _result: Dictionary
var _back_action: Callable
var _footer: HBoxContainer
var _page_transition: Tween
var _shell_tab := -1
var _tab_transition: Tween

func _ready() -> void:
	_load_menu_settings()
	if OS.get_cmdline_user_args().has("--legacy-ui") or OS.get_cmdline_user_args().has("--studio-validate"):
		_show_map()
	else:
		_show_main_menu()
	if "--studio-validate" in OS.get_cmdline_user_args():
		var path := "res://tests/thematic_cards_smoke.gd" if "--thematic-cards" in OS.get_cmdline_user_args() \
			else "res://tests/hero_lab_smoke.gd"
		if "--foundation-progression" in OS.get_cmdline_user_args():
			path = "res://tests/foundation_progression_smoke.gd"
		if "--horde-matrix" in OS.get_cmdline_user_args():
			path = "res://tests/wave_smoke.gd"
		var suite: Node = load(path).new()
		add_child.call_deferred(suite)

func _show_map() -> void:
	var use_shell := not OS.get_cmdline_user_args().has("--legacy-ui")
	if use_shell:
		_map_shell()
	else:
		_panel("MAP_TITLE")
	var world := WorldMap.new()
	world.refined_visual = use_shell
	world.permanent_max_energy = GlobalStore.snapshot()["energy"]
	world.completed = Ledger.totals()["completed"]
	world.stage_selected.connect(_select_stage)
	var layout: Control
	if use_shell:
		layout = Control.new()
	else:
		layout = HBoxContainer.new()
		layout.add_theme_constant_override("separation", 20)
	layout.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_content.add_child(layout)
	layout.add_child(world)
	world.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if use_shell:
		world.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		var map_tools := HBoxContainer.new()
		layout.add_child(map_tools)
		map_tools.mouse_filter = Control.MOUSE_FILTER_IGNORE
		map_tools.add_theme_constant_override("separation", 8)
		for factor in [1.0 / 1.15, 1.15]:
			var zoom_button := Button.new()
			zoom_button.text = "−" if factor < 1.0 else "+"
			zoom_button.custom_minimum_size = Vector2(40, 32)
			zoom_button.pressed.connect(func() -> void: world.zoom_map(factor, world.size * 0.5))
			map_tools.add_child(zoom_button)
		var center_button := Button.new()
		center_button.text = "◎"
		center_button.custom_minimum_size = Vector2(40, 32)
		center_button.pressed.connect(world.center_map)
		map_tools.add_child(center_button)
		var map_legend := Label.new()
		map_legend.text = tr("UI_MAP_LEGEND")
		map_legend.mouse_filter = Control.MOUSE_FILTER_IGNORE
		map_tools.add_child(map_legend)
		map_tools.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
		map_tools.offset_left = 12
		map_tools.offset_bottom = -12
		map_tools.offset_top = -12 - map_tools.get_combined_minimum_size().y
		map_tools.offset_right = 12 + map_tools.get_combined_minimum_size().x
	var panel := PanelContainer.new()
	panel.custom_minimum_size.x = 320 if use_shell else 300
	layout.add_child(panel)
	if use_shell:
		panel.theme_type_variation = &"DetailPanel"
		var fill := StyleBoxFlat.new()
		fill.bg_color = Color(0.045, 0.05, 0.06, 0.94)
		fill.border_color = Color(0.35, 0.29, 0.20, 0.8)
		fill.set_border_width_all(1)
		fill.set_content_margin_all(16)
		panel.add_theme_stylebox_override("panel", fill)
		panel.set_anchors_and_offsets_preset(Control.PRESET_RIGHT_WIDE)
		panel.offset_left = -344
		panel.offset_right = -12
		panel.offset_top = 12
		panel.offset_bottom = -12
		panel.hide()
		world.stage_inspected.connect(func(_index: int) -> void: _fade_visibility(panel, true))
		world.selection_cleared.connect(func() -> void: _fade_visibility(panel, false))
	var details := VBoxContainer.new()
	details.add_theme_constant_override("separation", 16)
	panel.add_child(details)
	var heading := Label.new()
	heading.text = tr("MAP_DETAILS")
	heading.add_theme_font_size_override("font_size", 22 if use_shell else 24)
	if use_shell:
		var title_row := HBoxContainer.new()
		details.add_child(title_row)
		heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		title_row.add_child(heading)
		var close := Button.new()
		close.text = "×"
		close.custom_minimum_size = Vector2(32, 32)
		close.pressed.connect(world.clear_selection)
		title_row.add_child(close)
		heading.add_theme_font_size_override("font_size", 14)
		world.stage_heading = Label.new()
		world.stage_heading.add_theme_font_size_override("font_size", 24)
		world.stage_heading.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		details.add_child(world.stage_heading)
		var artwork := TextureRect.new()
		artwork.name = "StageArtwork"
		artwork.custom_minimum_size.y = 100
		artwork.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		artwork.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		artwork.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var placeholder := ColorRect.new()
		placeholder.color = Color("#242729")
		placeholder.mouse_filter = Control.MOUSE_FILTER_IGNORE
		placeholder.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		artwork.add_child(placeholder)
		details.add_child(artwork)
	if not use_shell:
		details.add_child(heading)
	world.detail = Label.new()
	world.detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	world.detail.text = tr("MAP_SELECT_HINT")
	world.detail.size_flags_vertical = Control.SIZE_EXPAND_FILL
	details.add_child(world.detail)
	world.enter = Button.new()
	world.enter.text = tr("MAP_PREPARE")
	world.enter.custom_minimum_size.y = 40 if use_shell else 48
	world.enter.disabled = true
	world.enter.pressed.connect(world.confirm_selection)
	if use_shell:
		world.enter.theme_type_variation = &"PrimaryButton"
	details.add_child(world.enter)
	if not use_shell:
		world._inspect(0)
	var legend := Label.new()
	legend.text = tr("UI_MAP_LEGEND")
	if not use_shell:
		_content.add_child(legend)
	else:
		legend.free()



# Shared visibility transition for UI panels; the latest request wins.
func _fade_visibility(control: Control, reveal: bool) -> void:
	var previous: Tween = null
	if control.has_meta("visibility_tween"):
		previous = control.get_meta("visibility_tween") as Tween
	if previous != null and previous.is_valid():
		previous.kill()
	if reveal:
		if not control.visible:
			control.modulate.a = 0.0
			control.show()
	elif not control.visible:
		return
	var tween := control.create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	control.set_meta("visibility_tween", tween)
	tween.tween_property(control, "modulate:a", 1.0 if reveal else 0.0, 0.15)
	if not reveal:
		tween.tween_callback(control.hide)

func _map_shell(active_tab: int = 0) -> void:
	var existing: Control = null
	if is_instance_valid(_screen):
		existing = _screen.get_node_or_null("AppShell") as Control
	_shell_tab = active_tab
	_back_action = _show_settings
	if existing != null and not existing.is_queued_for_deletion():
		if _tab_transition != null and _tab_transition.is_valid():
			_tab_transition.kill()
		_content = existing.get_node("%Content") as VBoxContainer
		for child in _content.get_children():
			_content.remove_child(child)
			child.queue_free()
		var panel := existing.get_node("Margins/Layout/Panel") as Control
		panel.modulate.a = 1.0
		var old_art := existing.get_node_or_null("ScreenBackground")
		if old_art != null:
			existing.remove_child(old_art)
			old_art.queue_free()
		var old_shade := panel.get_node_or_null("ContentShade")
		if old_shade != null:
			panel.remove_child(old_shade)
			old_shade.queue_free()
		_apply_shell_background(existing, active_tab)
		var existing_nav := existing.get_node("%Navigation") as HBoxContainer
		for i in existing_nav.get_child_count():
			existing_nav.get_child(i).set_pressed_no_signal(i == active_tab)
		_footer = null
		return
	if is_instance_valid(_screen):
		_screen.queue_free()
	_screen = CanvasLayer.new()
	_screen.layer = 20
	add_child(_screen)
	var shell := AppShell.instantiate()
	_screen.add_child(shell)
	_apply_shell_background(shell, active_tab)
	_content = shell.get_node("%Content") as VBoxContainer
	_footer = null
	var nav := shell.get_node("%Navigation") as HBoxContainer
	var actions: Array[Callable] = [_show_map, _show_collection, _show_heroes, _show_global, _show_bestiary, _show_relics]
	var group := ButtonGroup.new()
	for i in nav.get_child_count():
		var tab := nav.get_child(i) as Button
		tab.button_group = group
		tab.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		tab.set_pressed_no_signal(i == active_tab)
		tab.pressed.connect(_transition_tab.bind(shell, actions[i], i))
	var header := nav.get_parent() as HBoxContainer
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(spacer)
	var souls := Label.new()
	var ashes := Label.new()
	souls.tooltip_text = tr("UI_HEADER_SOULS")
	ashes.tooltip_text = tr("UI_HEADER_ASHES")
	souls.mouse_filter = Control.MOUSE_FILTER_STOP
	ashes.mouse_filter = Control.MOUSE_FILTER_STOP
	header.add_child(souls)
	header.add_child(ashes)
	var refresh := func() -> void:
		var total := 0
		for balance in MasteryStore.snapshot()["balances"].values():
			total += int(balance)
		souls.text = "◆ " + str(total)
		ashes.text = "▲ " + str(GlobalStore.snapshot()["balance"])
	refresh.call()
	var timer := Timer.new()
	timer.wait_time = 0.5
	timer.autostart = true
	header.add_child(timer)
	timer.timeout.connect(refresh)
	var settings := Button.new()
	settings.text = "⚙"
	settings.tooltip_text = tr("UI_MENU_SETTINGS")
	settings.custom_minimum_size = Vector2(44, 44)
	settings.add_theme_font_size_override("font_size", 24)
	settings.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	header.add_child(settings)
	settings.pressed.connect(_show_settings)


func _transition_tab(shell: Control, action: Callable, target: int) -> void:
	if target == _shell_tab:
		shell.get_node("%Navigation").get_child(target).set_pressed_no_signal(true)
		return
	if _tab_transition != null and _tab_transition.is_valid():
		_tab_transition.kill()
	action.call()
	if not is_instance_valid(shell) or shell.get_parent() != _screen:
		return
	var panel := shell.get_node("Margins/Layout/Panel") as Control
	var artwork := shell.get_node_or_null("ScreenBackground") as Control
	panel.modulate.a = 0.0
	_tab_transition = shell.create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_tab_transition.tween_property(panel, "modulate:a", 1.0, 0.15)
	if artwork != null:
		artwork.modulate.a = 0.0
		_tab_transition.tween_property(artwork, "modulate:a", 1.0, 0.15)

func _apply_shell_background(shell: Control, active_tab: int) -> void:
	var backgrounds: Dictionary = {
		2: preload("res://assets/runtime/ui/backgrounds/heroes-background.png"),
		3: preload("res://assets/runtime/ui/backgrounds/mastery-tree-background.png"),
		4: preload("res://assets/runtime/ui/backgrounds/bestiary-background.png"),
		5: preload("res://assets/runtime/ui/backgrounds/relics-background.png"),
	}
	if not backgrounds.has(active_tab):
		return
	var artwork := TextureRect.new()
	artwork.name = "ScreenBackground"
	artwork.texture = backgrounds[active_tab]
	artwork.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	artwork.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	artwork.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	artwork.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shell.add_child(artwork)
	shell.move_child(artwork, 0)
	artwork.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var shade := ColorRect.new()
	shade.color = Color(0.035, 0.04, 0.05, 0.48)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	artwork.add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var panel := shell.get_node("Margins/Layout/Panel") as PanelContainer
	# Independent fill: the nine-slice frame has draw_center disabled.
	var content_shade := ColorRect.new()
	content_shade.name = "ContentShade"
	content_shade.color = Color(0.025, 0.028, 0.035, 0.64)
	content_shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content_shade.show_behind_parent = true
	panel.add_child(content_shade, false, Node.INTERNAL_MODE_FRONT)
	content_shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func _show_hero_lab() -> void:
	var return_focus := get_viewport().gui_get_focus_owner()
	_screen.hide()
	var lab := LabScene.instantiate()
	lab.classes = HeroChoices
	lab.exit_requested.connect(func() -> void:
		lab.queue_free()
		_screen.show()
		if is_instance_valid(return_focus):
			return_focus.grab_focus.call_deferred())
	add_child(lab)

func _show_collection() -> void:
	var refined := not OS.get_cmdline_user_args().has("--legacy-ui")
	if refined:
		_map_shell(1)
	else:
		_panel("COL_TITLE")
	var view := Collection.new()
	view.refined_visual = refined
	view.new_cards = _new_cards
	view.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_content.add_child(view)
	_back_action = _show_settings if refined else _show_map

func _show_heroes() -> void:
	var refined := not OS.get_cmdline_user_args().has("--legacy-ui")
	if refined:
		_map_shell(2)
	else:
		_panel("MASTERY_TITLE")
	var view := MasteryView.new()
	view.refined_visual = refined
	view.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_content.add_child(view)
	_back_action = _show_settings if refined else _show_map

func _show_global() -> void:
	var refined := not OS.get_cmdline_user_args().has("--legacy-ui")
	if refined:
		_map_shell(3)
	else:
		_panel("GM_TITLE")
	var view := GlobalView.new()
	view.refined_visual = refined
	view.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_content.add_child(view)
	_back_action = _show_settings if refined else _show_map

func _show_bestiary() -> void:
	var refined := not OS.get_cmdline_user_args().has("--legacy-ui")
	if refined:
		_map_shell(4)
	else:
		_panel("BX_TITLE")
	var view := BestiaryView.new()
	view.refined_visual = refined
	view.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_content.add_child(view)
	_back_action = _show_settings if refined else _show_map

func _show_relics() -> void:
	if not OS.get_cmdline_user_args().has("--legacy-ui"):
		_show_refined_relics()
		return
	_panel("RELIC_TITLE")
	var slots := HBoxContainer.new()
	_content.add_child(slots)
	var equipped := RelicStore.equipped()
	for i in 3:
		var slot := Button.new()
		slot.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		slot.custom_minimum_size.y = 90
		slot.text = tr("RELIC_EMBER") if i == 0 and not equipped.is_empty() else tr("RELIC_EMPTY")
		slot.disabled = true
		slots.add_child(slot)
	var filter := OptionButton.new()
	filter.add_item(tr("RELIC_ALL"))
	filter.add_item(tr("RELIC_ESSENCE"))
	_content.add_child(filter)
	var tile := Button.new()
	tile.custom_minimum_size = Vector2(220,120)
	tile.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	tile.text = tr("RELIC_EMBER") if RelicStore.unlocked() else "?"
	tile.disabled = not RelicStore.unlocked()
	_content.add_child(tile)
	var description := Label.new()
	description.text = tr("RELIC_EFFECT") if RelicStore.unlocked() else tr("RELIC_LOCKED")
	_content.add_child(description)
	var equip := Button.new()
	equip.text = tr("RELIC_UNEQUIP") if not equipped.is_empty() else tr("RELIC_EQUIP")
	equip.disabled = not RelicStore.unlocked()
	equip.pressed.connect(func() -> void:
		if RelicStore.set_equipped(RelicStore.equipped().is_empty()) == OK:
			_show_relics()
		else:
			description.text = tr("MASTERY_ERROR"))
	_content.add_child(equip)
	tile.pressed.connect(func() -> void: description.text = tr("RELIC_EFFECT"))
	filter.item_selected.connect(func(_index: int) -> void: tile.show())
	_back_action = _show_map

func _select_stage(definition: StageDefinition, title_key: String) -> void:
	_selected_stage = definition
	_protagonist = HeroChoices[9]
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
	map_tab.disabled = title_key not in ["MAP_TITLE", "COL_TITLE", "MASTERY_TITLE", "GM_TITLE", "BX_TITLE", "RELIC_TITLE"]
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
	collection_tab.disabled = title_key not in ["MAP_TITLE", "COL_TITLE", "MASTERY_TITLE", "GM_TITLE", "BX_TITLE", "RELIC_TITLE"]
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
	heroes_tab.disabled = title_key not in ["MAP_TITLE", "COL_TITLE", "MASTERY_TITLE", "GM_TITLE", "BX_TITLE", "RELIC_TITLE"]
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
	global_tab.disabled = title_key not in ["MAP_TITLE", "COL_TITLE", "MASTERY_TITLE", "GM_TITLE", "BX_TITLE", "RELIC_TITLE"]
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
	bestiary_tab.disabled = title_key not in ["MAP_TITLE", "COL_TITLE", "MASTERY_TITLE", "GM_TITLE", "BX_TITLE", "RELIC_TITLE"]
	bestiary_tab.pressed.connect(func() -> void:
		if title_key != "BX_TITLE":
			_show_bestiary()
		else:
			bestiary_tab.set_pressed_no_signal(true))
	nav.add_child(bestiary_tab)
	var relic_tab := Button.new()
	relic_tab.text = tr("RELIC_TITLE")
	relic_tab.disabled = title_key not in ["MAP_TITLE", "COL_TITLE", "MASTERY_TITLE", "GM_TITLE", "BX_TITLE", "RELIC_TITLE"]
	relic_tab.pressed.connect(_show_relics)
	nav.add_child(relic_tab)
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
	if not OS.get_cmdline_user_args().has("--legacy-ui"):
		_show_refined_preparation()
		return
	_panel("SLICE_PREP")
	_label(tr(_selected_title))
	var arsenal := Label.new()
	arsenal.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if not _selected_stage.boss_id.is_empty():
		var choice := OptionButton.new()
		for definition in HeroChoices:
			choice.add_item(tr(HeroConfig.name_key(definition.id)))
		choice.select(9)
		choice.item_selected.connect(func(index: int) -> void:
			_protagonist = HeroChoices[index]
			_preview_arsenal(arsenal))
		_content.add_child(choice)
	else:
		_label(tr("HERO_KNIGHT_NAME"))
	_content.add_child(arsenal)
	_preview_arsenal(arsenal)
	if not RelicStore.equipped().is_empty():
		_label(tr("RELIC_EMBER"))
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


func _show_refined_preparation() -> void:
	var previous_content := _content
	var previous_footer := _footer
	var previous_back := _back_action
	var shell := _screen.get_child(0) as Control
	var focus_owner := get_viewport().gui_get_focus_owner()
	if focus_owner != null:
		focus_owner.release_focus()
	var focus_modes: Dictionary = {}
	for node in shell.find_children("*", "Control", true, false):
		if node.focus_mode != Control.FOCUS_NONE:
			focus_modes[node] = node.focus_mode
			node.focus_mode = Control.FOCUS_NONE
	var overlay := ColorRect.new()
	overlay.name = "SettingsOverlay"
	overlay.color = Color(0, 0, 0, 0.72)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shell.add_child(overlay)
	var modal := PanelContainer.new()
	modal.theme_type_variation = &"ModalPanel"
	overlay.add_child(modal)
	modal.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	modal.offset_left = 100
	modal.offset_right = -100
	modal.offset_top = 72
	modal.offset_bottom = -72
	var body := VBoxContainer.new()
	body.add_theme_constant_override("separation", 10)
	modal.add_child(body)
	_content = body
	var close_modal := func() -> void:
		overlay.queue_free()
		_content = previous_content
		_footer = previous_footer
		_back_action = previous_back
		for node in focus_modes:
			if is_instance_valid(node):
				node.focus_mode = focus_modes[node]
	_back_action = close_modal
	var title := Label.new()
	title.text = tr("SLICE_PREP") + " — " + tr(_selected_title)
	title.add_theme_font_size_override("font_size", 20)
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_content.add_child(title)
	var columns := HBoxContainer.new()
	columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	columns.add_theme_constant_override("separation", 12)
	_content.add_child(columns)
	var hero := _prep_column(columns, "PREP_PROTAGONIST", 1.0)
	var portrait := ColorRect.new()
	portrait.name = "HeroArtwork"
	portrait.color = Color("#242729")
	portrait.custom_minimum_size.y = 96
	portrait.size_flags_vertical = Control.SIZE_EXPAND_FILL
	portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hero.add_child(portrait)
	var arsenal := _prep_column(columns, "PREP_ARSENAL", 1.92)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	arsenal.add_child(scroll)
	var cards := GridContainer.new()
	cards.columns = 3
	cards.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cards.add_theme_constant_override("h_separation", 8)
	cards.add_theme_constant_override("v_separation", 8)
	scroll.add_child(cards)
	if not _selected_stage.boss_id.is_empty():
		var choice := OptionButton.new()
		for definition in HeroChoices:
			choice.add_item(tr(HeroConfig.name_key(definition.id)))
		choice.select(HeroChoices.find(_protagonist))
		choice.item_selected.connect(func(index: int) -> void:
			_protagonist = HeroChoices[index]
			_fill_prep_cards(cards))
		hero.add_child(choice)
	else:
		var name_label := Label.new()
		name_label.text = tr("HERO_KNIGHT_NAME")
		name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		hero.add_child(name_label)
	hero.move_child(portrait, 2)
	_fill_prep_cards(cards)
	var details := _prep_column(columns, "PREP_DETAILS", 1.17)
	var objective := Label.new()
	objective.text = tr("PREP_OBJECTIVE")
	details.add_child(objective)
	var rules := Label.new()
	rules.text = tr("SLICE_RULES")
	rules.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	details.add_child(rules)
	details.add_child(HSeparator.new())
	var relic_title := Label.new()
	relic_title.text = tr("PREP_RELICS")
	details.add_child(relic_title)
	var relic := Label.new()
	relic.text = tr("PREP_NO_RELIC") if RelicStore.equipped().is_empty() else tr("RELIC_EMBER")
	relic.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if RelicStore.equipped().is_empty():
		details.add_child(relic)
	else:
		var relic_row := HBoxContainer.new()
		details.add_child(relic_row)
		var relic_icon := ColorRect.new()
		relic_icon.color = Color("#242729")
		relic_icon.custom_minimum_size = Vector2(48, 48)
		relic_row.add_child(relic_icon)
		var relic_info := VBoxContainer.new()
		relic_info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		relic_row.add_child(relic_info)
		relic_info.add_child(relic)
		var effect := Label.new()
		effect.text = tr("RELIC_EFFECT")
		effect.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		relic_info.add_child(effect)
	_footer = HBoxContainer.new()
	body.add_child(_footer)
	_button("MAP_BACK", close_modal)
	var back := _footer.get_child(_footer.get_child_count() - 1) as Button
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_footer.add_child(spacer)
	_button("SLICE_START", _start)
	var start := _footer.get_child(_footer.get_child_count() - 1) as Button
	start.theme_type_variation = &"PrimaryButton"
	start.custom_minimum_size = Vector2(180, 40)
	back.custom_minimum_size.y = 36
	for node in modal.find_children("*", "Control", true, false):
		if node is Label or node is Button:
			if not node.has_theme_font_size_override("font_size"):
				node.add_theme_font_size_override("font_size", 14)

func _prep_column(parent: HBoxContainer, key: String, ratio: float) -> VBoxContainer:
	var panel := PanelContainer.new()
	panel.theme_type_variation = &"DetailPanel"
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.size_flags_stretch_ratio = ratio
	parent.add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 12)
	panel.add_child(column)
	var heading := Label.new()
	heading.text = tr(key)
	heading.add_theme_font_size_override("font_size", 16)
	column.add_child(heading)
	return column

func _fill_prep_cards(grid: GridContainer) -> void:
	for child in grid.get_children():
		grid.remove_child(child)
		child.queue_free()
	var hero_id := String(_protagonist.id)
	var temporary := hero_id if _selected_stage.boss_id.is_empty() else ""
	for card in ThemeCards.eligible(hero_id, temporary, Ledger.totals()["completed"], 10):
		var panel := PanelContainer.new()
		panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		panel.custom_minimum_size = Vector2(88, 132)
		grid.add_child(panel)
		var content := VBoxContainer.new()
		panel.add_child(content)
		var artwork := ColorRect.new()
		artwork.color = Color("#242729")
		artwork.custom_minimum_size.y = 48
		artwork.size_flags_vertical = Control.SIZE_EXPAND_FILL
		artwork.mouse_filter = Control.MOUSE_FILTER_IGNORE
		content.add_child(artwork)
		var label := Label.new()
		label.text = card.display_title()
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.custom_minimum_size.y = 34
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.custom_minimum_size.x = 62
		label.add_theme_font_size_override("font_size", 12)
		content.add_child(label)
		content.move_child(label, 0)
		var cost := Label.new()
		cost.text = tr("PREP_ENERGY") % card.cost
		cost.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cost.add_theme_font_size_override("font_size", 12)
		content.add_child(cost)

func _preview_arsenal(label: Label) -> void:
	var hero_id := String(_protagonist.id)
	var temporary := hero_id if _selected_stage.boss_id.is_empty() else ""
	var names := PackedStringArray()
	for card in ThemeCards.eligible(hero_id, temporary, Ledger.totals()["completed"], 10):
		names.append(tr("CARD_COST") % [card.display_title(), card.cost])
	label.text = tr("THEME_PREP_POOL") % " · ".join(names)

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
	_battle.set("protagonist", _protagonist)
	_battle.connect("completed", _finish)
	add_child(_battle)

func _finish(result: Dictionary) -> void:
	_new_relic = result.get("won", false) and result.get("stage", "") == "boss_varkhan" and not RelicStore.unlocked()
	_result = result
	_battle.queue_free()
	_battle = null
	_show_results()

func _result_line(parent: VBoxContainer, value: String, heading := false) -> void:
	var label := Label.new()
	label.text = value
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", 20 if heading else 17)
	if heading:
		label.add_theme_color_override("font_color", Color("#d9b77a"))
	parent.add_child(label)

func _result_column(parent: HBoxContainer, heading: String) -> VBoxContainer:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	parent.add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 8)
	panel.add_child(column)
	_result_line(column, heading, true)
	column.add_child(HSeparator.new())
	return column

func _show_results() -> void:
	var stage_id := String(_result.get("stage", ""))
	var completed: Dictionary = Ledger.totals()["completed"]
	var first_win := bool(_result.get("won", false)) and not completed.has(stage_id)
	var saved := Ledger.commit_run(_run_id, _result) == OK
	if saved and first_win:
		for card in ThemeCards.Definitions.cards:
			if not card.unlock_stage.is_empty() and String(card.unlock_stage) == stage_id:
				_new_cards[card.id] = true
	_panel("SLICE_VICTORY" if _result["won"] else "SLICE_DEFEAT")
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_content.add_child(scroll)
	var body := VBoxContainer.new()
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 12)
	scroll.add_child(body)
	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation", 12)
	body.add_child(columns)
	var performance := _result_column(columns, tr("RESULT_PERFORMANCE"))
	_result_line(performance, tr("SLICE_TIME") % [floori(float(_result["seconds"]) / 60.0), int(_result["seconds"]) % 60])
	_result_line(performance, tr("SLICE_WAVES") % [_result["waves"], _result["wave_total"]])
	var kills := _result_column(columns, tr("SLICE_KILLS"))
	var kill_total := 0
	for key in _result["kills"]:
		kill_total += int(_result["kills"][key])
	_result_line(kills, tr("RESULT_TOTAL_KILLS") % kill_total, true)
	for key in _result["kills"]:
		_result_line(kills, "%s: %d" % [tr("SLICE_ENEMY_" + String(key).to_upper()), _result["kills"][key]])
	var rewards := _result_column(columns, tr("RESULT_REWARDS"))
	_result_line(rewards, tr("GM_REWARD") % int(_result.get("ashes", 0)))
	_result_line(rewards, tr("SLICE_SOULS"), true)
	if _result["souls"].is_empty():
		_result_line(rewards, "0")
	else:
		for key in _result["souls"]:
			_result_line(rewards, "%s: +%d" % [tr(HeroConfig.name_key(StringName(key))), _result["souls"][key]])
	if saved and _new_relic:
		var relic_panel := PanelContainer.new()
		body.add_child(relic_panel)
		var relic_column := VBoxContainer.new()
		relic_panel.add_child(relic_column)
		_result_line(relic_column, tr("RELIC_REWARD") % tr("RELIC_EMBER"), true)
		_result_line(relic_column, tr("RELIC_EFFECT"))
	var status := Label.new()
	status.text = tr("SLICE_SAVED" if saved else "SLICE_SAVE_ERROR")
	status.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status.add_theme_font_size_override("font_size", 16)
	_footer.add_child(status)
	if saved:
		_button("MAP_BACK", _show_map)
		_back_action = _show_map
	else:
		_button("SLICE_RETRY", _show_results)


func _show_refined_relics() -> void:
	_map_shell(5)
	var unlocked := RelicStore.unlocked()
	var equipped := not RelicStore.equipped().is_empty()
	var layout := HBoxContainer.new()
	layout.size_flags_vertical = Control.SIZE_EXPAND_FILL
	layout.add_theme_constant_override("separation", 12)
	_content.add_child(layout)
	var collection := PanelContainer.new()
	collection.theme_type_variation = &"DetailPanel"
	collection.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	collection.size_flags_stretch_ratio = 1.6
	layout.add_child(collection)
	var left := VBoxContainer.new()
	left.add_theme_constant_override("separation", 12)
	collection.add_child(left)
	var heading := Label.new()
	heading.text = tr("RELIC_TITLE")
	heading.add_theme_font_size_override("font_size", 20)
	left.add_child(heading)
	var filter := OptionButton.new()
	filter.add_item(tr("RELIC_ALL"))
	filter.add_item(tr("RELIC_ESSENCE"))
	filter.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	left.add_child(filter)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	left.add_child(scroll)
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 12)
	scroll.add_child(grid)
	var tile := Button.new()
	tile.theme_type_variation = &"RosterRow"
	tile.custom_minimum_size = Vector2(150, 130)
	tile.text = tr("RELIC_EMBER") if unlocked else "?"
	tile.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tile.toggle_mode = true
	tile.set_pressed_no_signal(true)
	grid.add_child(tile)
	tile.pressed.connect(func() -> void: tile.set_pressed_no_signal(true))
	var detail := PanelContainer.new()
	detail.theme_type_variation = &"DetailPanel"
	detail.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	layout.add_child(detail)
	var right := VBoxContainer.new()
	right.add_theme_constant_override("separation", 12)
	detail.add_child(right)
	var title := Label.new()
	title.text = tr("RELIC_EMBER") if unlocked else "?"
	title.add_theme_font_size_override("font_size", 20)
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	right.add_child(title)
	var preview := ColorRect.new()
	preview.color = Color("#242729")
	preview.custom_minimum_size = Vector2(0, 120)
	preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
	right.add_child(preview)
	var description := Label.new()
	description.text = tr("RELIC_EFFECT") if unlocked else tr("RELIC_LOCKED")
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	right.add_child(description)
	var equip := Button.new()
	equip.text = tr("RELIC_UNEQUIP") if equipped else tr("RELIC_EQUIP")
	equip.disabled = not unlocked
	equip.custom_minimum_size.y = 40
	right.add_child(equip)
	equip.pressed.connect(func() -> void:
		if RelicStore.set_equipped(RelicStore.equipped().is_empty()) == OK:
			_show_refined_relics()
		else:
			description.text = tr("MASTERY_ERROR"))
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right.add_child(spacer)
	var slot_heading := Label.new()
	slot_heading.text = tr("RELIC_EQUIPPED_TITLE")
	right.add_child(slot_heading)
	var slots := HBoxContainer.new()
	slots.add_theme_constant_override("separation", 8)
	right.add_child(slots)
	for i in 3:
		var slot := PanelContainer.new()
		slot.theme_type_variation = &"UpgradeRow"
		slot.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		slot.custom_minimum_size.y = 64
		slots.add_child(slot)
		var label := Label.new()
		label.text = tr("RELIC_EMBER") if i == 0 and equipped else tr("RELIC_EMPTY")
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		label.add_theme_font_size_override("font_size", 13)
		slot.add_child(label)
	filter.item_selected.connect(func(_index: int) -> void: tile.show())


func _show_main_menu() -> void:
	_back_action = Callable()
	if is_instance_valid(_screen):
		_screen.queue_free()
	_screen = CanvasLayer.new()
	_screen.layer = 20
	add_child(_screen)
	var background := ColorRect.new()
	background.color = Color("#101214")
	_screen.add_child(background)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.theme = preload("res://resources/ui/ashen_theme.tres")
	var artwork := TextureRect.new()
	artwork.name = "MenuArtwork"
	artwork.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	artwork.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	artwork.mouse_filter = Control.MOUSE_FILTER_IGNORE
	background.add_child(artwork)
	artwork.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var margins := MarginContainer.new()
	background.add_child(margins)
	margins.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right"]:
		margins.add_theme_constant_override("margin_" + side, 64)
	for side in ["top", "bottom"]:
		margins.add_theme_constant_override("margin_" + side, 32)
	var layout := HBoxContainer.new()
	margins.add_child(layout)
	var column := VBoxContainer.new()
	column.custom_minimum_size.x = 300
	column.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	column.add_theme_constant_override("separation", 14)
	layout.add_child(column)
	var brand := Label.new()
	brand.text = "ASHEN SOULS"
	brand.add_theme_font_size_override("font_size", 38)
	brand.add_theme_color_override("font_color", Color("#d7b77a"))
	column.add_child(brand)
	var gap := Control.new()
	gap.custom_minimum_size.y = 20
	column.add_child(gap)
	var play := Button.new()
	play.text = tr("UI_MENU_PLAY")
	play.theme_type_variation = &"PrimaryButton"
	play.custom_minimum_size.y = 44
	play.pressed.connect(_show_map)
	column.add_child(play)
	var settings := Button.new()
	settings.text = tr("UI_MENU_SETTINGS")
	settings.custom_minimum_size.y = 40
	settings.pressed.connect(_show_settings)
	column.add_child(settings)
	var quit := Button.new()
	quit.text = tr("UI_MENU_QUIT")
	quit.custom_minimum_size.y = 40
	quit.pressed.connect(func() -> void: get_tree().quit())
	column.add_child(quit)


const MENU_SETTINGS_PATH := "user://ui_settings.cfg"

func _load_menu_settings() -> void:
	if OS.get_cmdline_user_args().has("--studio-validate"):
		return
	var config := ConfigFile.new()
	if config.load(MENU_SETTINGS_PATH) != OK:
		return
	var locale := str(config.get_value("display", "locale", TranslationServer.get_locale()))
	if locale in ["en", "pt_BR"]:
		TranslationServer.set_locale(locale)
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if bool(config.get_value("display", "fullscreen", false)) else DisplayServer.WINDOW_MODE_WINDOWED)
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(0.001, float(config.get_value("audio", "volume", 1.0)))))
	AudioServer.set_bus_mute(0, float(config.get_value("audio", "volume", 1.0)) <= 0.0)

func _show_settings() -> void:
	if _screen.has_node("SettingsOverlay"):
		return
	var from_shell := _screen.get_child_count() > 0 and _screen.get_child(0).name == &"AppShell"
	var overlay := ColorRect.new()
	overlay.color = Color(0, 0, 0, 0.72)
	var previous_focus := get_viewport().gui_get_focus_owner()
	if is_instance_valid(previous_focus):
		previous_focus.release_focus()
	_screen.add_child(overlay)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.theme = preload("res://resources/ui/ashen_theme.tres")
	var center := CenterContainer.new()
	overlay.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var panel := PanelContainer.new()
	panel.theme_type_variation = &"ModalPanel"
	panel.custom_minimum_size.x = 480
	center.add_child(panel)
	var fill := StyleBoxFlat.new()
	fill.bg_color = Color("#191b1d")
	fill.border_color = Color("#796346")
	fill.set_border_width_all(1)
	for side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
		fill.set_content_margin(side, 24)
	panel.add_theme_stylebox_override("panel", fill)
	var body := VBoxContainer.new()
	body.add_theme_constant_override("separation", 16)
	panel.add_child(body)
	var heading := Label.new()
	heading.text = tr("UI_MENU_SETTINGS")
	heading.add_theme_font_size_override("font_size", 24)
	body.add_child(heading)
	var language := OptionButton.new()
	language.add_item("English")
	language.add_item("Português (Brasil)")
	language.select(1 if TranslationServer.get_locale().begins_with("pt") else 0)
	var fullscreen := CheckButton.new()
	fullscreen.button_pressed = DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
	var volume := HSlider.new()
	volume.min_value = 0
	volume.max_value = 100
	volume.step = 5
	volume.value = 0.0 if AudioServer.is_bus_mute(0) else roundf(db_to_linear(AudioServer.get_bus_volume_db(0)) * 100)
	for entry in [["UI_SETTINGS_LANGUAGE", language], ["UI_SETTINGS_FULLSCREEN", fullscreen], ["UI_SETTINGS_VOLUME", volume]]:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 16)
		body.add_child(row)
		var label := Label.new()
		label.text = tr(entry[0])
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(label)
		var control: Control = entry[1]
		control.custom_minimum_size.x = 190
		row.add_child(control)
	var status := Label.new()
	body.add_child(status)
	var actions := HBoxContainer.new()
	actions.alignment = BoxContainer.ALIGNMENT_END
	actions.add_theme_constant_override("separation", 12)
	body.add_child(actions)
	var cancel := Button.new()
	cancel.text = tr("UI_SETTINGS_CANCEL")
	cancel.custom_minimum_size = Vector2(110, 36)
	actions.add_child(cancel)
	var apply := Button.new()
	apply.text = tr("UI_SETTINGS_APPLY")
	apply.theme_type_variation = &"PrimaryButton"
	apply.custom_minimum_size = Vector2(110, 36)
	actions.add_child(apply)
	var previous_back := _back_action
	var dismiss := func() -> void:
		_back_action = previous_back
		overlay.queue_free()
		if is_instance_valid(previous_focus):
			previous_focus.grab_focus()
	_back_action = dismiss
	if OS.is_debug_build():
		var lab_button := Button.new()
		lab_button.text = tr("LAB_TITLE")
		body.add_child(lab_button)
		lab_button.pressed.connect(func() -> void:
			dismiss.call()
			_show_hero_lab())
	cancel.pressed.connect(dismiss)
	apply.pressed.connect(func() -> void:
		var config := ConfigFile.new()
		var locale := "pt_BR" if language.selected == 1 else "en"
		config.set_value("display", "locale", locale)
		config.set_value("display", "fullscreen", fullscreen.button_pressed)
		config.set_value("audio", "volume", volume.value / 100.0)
		if config.save(MENU_SETTINGS_PATH) != OK:
			status.text = tr("UI_SETTINGS_ERROR")
			return
		_load_menu_settings()
		if from_shell:
			var tabs: Array[Callable] = [_show_map, _show_collection, _show_heroes, _show_global, _show_bestiary, _show_relics]
			tabs[_shell_tab].call()
		else:
			_show_main_menu())
