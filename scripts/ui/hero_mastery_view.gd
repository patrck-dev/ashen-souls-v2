extends HBoxContainer

const Store := preload("res://scripts/stages/hero_mastery.gd")
const Classes := ["alchemist", "archer", "assassin", "barbarian", "bard", "cleric", "druid", "firemage", "guardian", "knight", "lancer", "mage", "necromancer", "paladin"]
var refined_visual := false
var selected := "knight"
var details: VBoxContainer
var profile: VBoxContainer
var buttons: Dictionary = {}
var status := ""

func _ready() -> void:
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
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(list)
	if refined_visual:
		list.add_theme_constant_override("separation", 3)
		var heading := Label.new()
		heading.text = tr("COL_CLASSES")
		list.add_child(heading)
	var ordered := Classes.duplicate()
	if refined_visual:
		ordered.erase("knight")
		ordered.sort_custom(func(a: String, b: String) -> bool:
			return tr(HeroConfig.name_key(StringName(a))).naturalnocasecmp_to(tr(HeroConfig.name_key(StringName(b)))) < 0)
		ordered.push_front("knight")
	for hero_id in ordered:
		var button := Button.new()
		button.text = tr(HeroConfig.name_key(StringName(hero_id)))
		if refined_visual:
			button.theme_type_variation = &"CollectionRow"
			button.alignment = HORIZONTAL_ALIGNMENT_LEFT
			button.custom_minimum_size.y = 30
			button.add_theme_font_size_override("font_size", 14)
		button.toggle_mode = true
		button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		button.pressed.connect(_select.bind(hero_id))
		list.add_child(button)
		buttons[hero_id] = button
	var profile_panel := PanelContainer.new()
	profile_panel.custom_minimum_size.x = 220 if refined_visual else 300
	if refined_visual:
		profile_panel.theme_type_variation = &"DetailPanel"
	profile_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_child(profile_panel)
	profile = VBoxContainer.new()
	profile.add_theme_constant_override("separation", 12)
	profile_panel.add_child(profile)
	var panel := PanelContainer.new()
	panel.size_flags_stretch_ratio = 1.65 if refined_visual else 1.25
	if refined_visual:
		panel.theme_type_variation = &"DetailPanel"
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_child(panel)
	details = VBoxContainer.new()
	details.add_theme_constant_override("separation", 10 if refined_visual else 14)
	var detail_scroll := ScrollContainer.new()
	detail_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	panel.add_child(detail_scroll)
	details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	detail_scroll.add_child(details)
	_refresh()

func _select(hero_id: String) -> void:
	selected = hero_id
	status = ""
	_refresh()

func _label(value: String, font_size: int = 18) -> void:
	var label := Label.new()
	label.text = value
	label.add_theme_font_size_override("font_size", mini(font_size, 16) if refined_visual else font_size)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	details.add_child(label)

func _refresh() -> void:
	for child in profile.get_children():
		profile.remove_child(child)
		child.queue_free()
	for child in details.get_children():
		details.remove_child(child)
		child.queue_free()
	for hero_id in buttons:
		buttons[hero_id].set_pressed_no_signal(hero_id == selected)
	var state := Store.snapshot()
	var levels: Dictionary = state["levels"].get(selected, {})
	var balance := int(state["balances"].get(selected, 0))
	var points := Store.points(levels)
	var name_label := Label.new()
	name_label.text = tr(HeroConfig.name_key(StringName(selected)))
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.add_theme_font_size_override("font_size", 22 if refined_visual else 26)
	profile.add_child(name_label)
	var portrait := ColorRect.new()
	portrait.color = Color("#30291f")
	portrait.custom_minimum_size.y = 140
	if refined_visual:
		portrait.size_flags_vertical = Control.SIZE_EXPAND_FILL
		portrait.color = Color("#242729")
	profile.add_child(portrait)
	var rank_label := Label.new()
	rank_label.text = tr("MASTERY_RANK") % [tr("MASTERY_ASCENDED" if points >= 30 else ("MASTERY_ELITE" if points >= 15 else ("MASTERY_VETERAN" if points >= 8 else ("MASTERY_ADEPT" if points >= 3 else "MASTERY_AWAKENED")))), points]
	rank_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if refined_visual:
		rank_label.add_theme_font_size_override("font_size", 14)
	profile.add_child(rank_label)
	var progress := ProgressBar.new()
	progress.max_value = 30
	progress.value = points
	profile.add_child(progress)
	var ultimate := Label.new()
	ultimate.text = tr("MASTERY_ULTIMATE") + "\n" + tr("MASTERY_ULTIMATE_PENDING") + "\n" + tr("MASTERY_ULTIMATE_ELITE")
	ultimate.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if refined_visual:
		ultimate.add_theme_font_size_override("font_size", 13)
	profile.add_child(ultimate)
	_label(tr("MASTERY_BALANCE") % balance, 24)
	for category in Store.Categories:
		var level := int(levels.get(category, 0))
		var summary := tr("MASTERY_" + category.to_upper()) + " · %d / 5 · %s%d%%" % [level, "-" if category == "skill_recovery" else "+", roundi(level * Store.Rates[category] * 100)]
		var target: Container = details
		if refined_visual:
			var section := PanelContainer.new()
			section.theme_type_variation = &"UpgradeRow"
			details.add_child(section)
			var row := HBoxContainer.new()
			row.add_theme_constant_override("separation", 16)
			section.add_child(row)
			var info := VBoxContainer.new()
			info.add_theme_constant_override("separation", 5)
			info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			row.add_child(info)
			var label := Label.new()
			label.text = tr("MASTERY_" + category.to_upper())
			label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			label.add_theme_font_size_override("font_size", 14)
			info.add_child(label)
			var stats := Label.new()
			stats.text = "%d / 5   ·   %s%d%%" % [level, "-" if category == "skill_recovery" and level > 0 else "+", roundi(level * Store.Rates[category] * 100)]
			stats.add_theme_font_size_override("font_size", 12)
			stats.add_theme_color_override("font_color", Color("#b8b4ab"))
			info.add_child(stats)
			var bar := ProgressBar.new()
			bar.max_value = 5
			bar.value = level
			bar.show_percentage = false
			bar.theme_type_variation = &"UpgradeProgress"
			bar.custom_minimum_size.y = 6
			info.add_child(bar)
			target = row
		else:
			_label(summary)
		var button := Button.new()
		button.text = tr("MASTERY_MAX") if level >= 5 else tr("MASTERY_BUY") % Store.Costs[level]
		button.disabled = not Store.available(category, levels) or level >= 5 or balance < Store.Costs[mini(level, 4)]
		if not Store.available(category, levels):
			button.text = tr("MASTERY_REQUIRES_ADEPT")
		button.pressed.connect(_purchase.bind(category))
		if refined_visual:
			button.add_theme_font_size_override("font_size", 14)
			if level < 5 and Store.available(category, levels):
				button.text = tr("MASTERY_BUY_SHORT") % Store.Costs[level]
			button.custom_minimum_size = Vector2(150, 36)
			button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			button.tooltip_text = tr("MASTERY_BUY") % Store.Costs[level] if level < 5 and Store.available(category, levels) else button.text
		target.add_child(button)
	if not status.is_empty():
		_label(tr(status))

func _purchase(category: String) -> void:
	status = "MASTERY_SAVED" if Store.purchase(selected, category) == OK else "MASTERY_ERROR"
	_refresh()
