extends HBoxContainer

const Store := preload("res://scripts/stages/hero_mastery.gd")
const Classes := ["alchemist", "archer", "assassin", "barbarian", "bard", "cleric", "druid", "firemage", "guardian", "knight", "lancer", "mage", "necromancer", "paladin"]
var selected := "knight"
var details: VBoxContainer
var profile: VBoxContainer
var buttons: Dictionary = {}
var status := ""

func _ready() -> void:
	add_theme_constant_override("separation", 16)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size.x = 220
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(list)
	for hero_id in Classes:
		var button := Button.new()
		button.text = tr(HeroConfig.name_key(StringName(hero_id)))
		button.toggle_mode = true
		button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		button.pressed.connect(_select.bind(hero_id))
		list.add_child(button)
		buttons[hero_id] = button
	var profile_panel := PanelContainer.new()
	profile_panel.custom_minimum_size.x = 300
	profile_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_child(profile_panel)
	profile = VBoxContainer.new()
	profile.add_theme_constant_override("separation", 12)
	profile_panel.add_child(profile)
	var panel := PanelContainer.new()
	panel.size_flags_stretch_ratio = 1.25
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_child(panel)
	details = VBoxContainer.new()
	details.add_theme_constant_override("separation", 14)
	panel.add_child(details)
	_refresh()

func _select(hero_id: String) -> void:
	selected = hero_id
	status = ""
	_refresh()

func _label(value: String, font_size: int = 18) -> void:
	var label := Label.new()
	label.text = value
	label.add_theme_font_size_override("font_size", font_size)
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
	var points := int(levels.get("attack", 0)) + int(levels.get("vitality", 0))
	var name_label := Label.new()
	name_label.text = tr(HeroConfig.name_key(StringName(selected)))
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.add_theme_font_size_override("font_size", 26)
	profile.add_child(name_label)
	var portrait := ColorRect.new()
	portrait.color = Color("#30291f")
	portrait.custom_minimum_size.y = 140
	profile.add_child(portrait)
	var rank_label := Label.new()
	rank_label.text = tr("MASTERY_RANK") % [tr("MASTERY_VETERAN" if points >= 8 else ("MASTERY_ADEPT" if points >= 3 else "MASTERY_AWAKENED")), points]
	rank_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	profile.add_child(rank_label)
	var progress := ProgressBar.new()
	progress.max_value = 30
	progress.value = points
	profile.add_child(progress)
	_label(tr("MASTERY_BALANCE") % balance, 24)
	for category in Store.Categories:
		var level := int(levels.get(category, 0))
		_label(tr("MASTERY_" + category.to_upper()) + " · %d / 5 · +%d%%" % [level, roundi(level * Store.Rates[category] * 100)])
		var button := Button.new()
		button.text = tr("MASTERY_MAX") if level >= 5 else tr("MASTERY_BUY") % Store.Costs[level]
		button.disabled = level >= 5 or balance < Store.Costs[mini(level, 4)]
		button.pressed.connect(_purchase.bind(category))
		details.add_child(button)
	for key in ["UI_SPEED", "UI_RANGE", "UI_RECOVERY", "UI_POWER"]:
		var pending := Button.new()
		pending.text = tr(key) + " · " + tr("UI_PENDING")
		pending.disabled = true
		details.add_child(pending)
	if not status.is_empty():
		_label(tr(status))

func _purchase(category: String) -> void:
	status = "MASTERY_SAVED" if Store.purchase(selected, category) == OK else "MASTERY_ERROR"
	_refresh()
