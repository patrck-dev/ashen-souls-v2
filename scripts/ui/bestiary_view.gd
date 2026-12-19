extends VBoxContainer

const Store := preload("res://scripts/stages/bestiary.gd")
var refined_visual := false
var state: Dictionary
var selected := 0
var profile: VBoxContainer
var progression: VBoxContainer
var roster: Array[Button] = []

func _ready() -> void:
	state = Store.snapshot()
	var summary := Label.new()
	var discovered := 0
	var mastered := 0
	var total := 0
	for species in Store.Species.lightweight_pool:
		var count := int(state["kills"].get(String(species.id), 0))
		discovered += int(count > 0)
		mastered += int(Store.rank(count) == 3)
		total += count
	summary.text = tr("BX_SUMMARY") % [discovered, Store.Species.lightweight_pool.size(), mastered, total]
	add_child(summary)
	if refined_visual:
		add_theme_constant_override("separation", 12)
		summary.add_theme_font_size_override("font_size", 16)
	var layout := HBoxContainer.new()
	layout.size_flags_vertical = Control.SIZE_EXPAND_FILL
	layout.add_theme_constant_override("separation", 12)
	add_child(layout)
	var list := VBoxContainer.new()
	list.custom_minimum_size.x = 220
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size.x = 240
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	if refined_visual:
		var list_panel := PanelContainer.new()
		list_panel.theme_type_variation = &"ListingPanel"
		layout.add_child(list_panel)
		list_panel.add_child(scroll)
		list.add_theme_constant_override("separation", 4)
	else:
		layout.add_child(scroll)
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(list)
	for i in Store.Species.lightweight_pool.size():
		var species: EnemySpecies = Store.Species.lightweight_pool[i]
		var count := int(state["kills"].get(String(species.id), 0))
		var button := Button.new()
		button.text = tr("SLICE_ENEMY_" + String(species.id).to_upper()) if count > 0 else "?"
		button.toggle_mode = true
		if refined_visual:
			button.theme_type_variation = &"RosterRow"
			button.alignment = HORIZONTAL_ALIGNMENT_LEFT
			button.custom_minimum_size.y = 32
		button.pressed.connect(_select.bind(i))
		list.add_child(button)
		roster.append(button)
	for i in 2:
		var panel := PanelContainer.new()
		panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if refined_visual:
			panel.theme_type_variation = &"DetailPanel"
			panel.size_flags_stretch_ratio = 1.0 if i == 0 else 1.2
		layout.add_child(panel)
		var column := VBoxContainer.new()
		column.add_theme_constant_override("separation", 12)
		if refined_visual:
			var content_scroll := ScrollContainer.new()
			content_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
			panel.add_child(content_scroll)
			column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			content_scroll.add_child(column)
		else:
			panel.add_child(column)
		if i == 0:
			profile = column
		else:
			progression = column
	_select(0)

func _label(parent: VBoxContainer, value: String, font_size := 18) -> void:
	var label := Label.new()
	label.text = value
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", font_size)
	parent.add_child(label)

func _select(index: int) -> void:
	selected = index
	for i in roster.size():
		roster[i].set_pressed_no_signal(i == index)
	for column in [profile, progression]:
		for child in column.get_children():
			column.remove_child(child)
			child.queue_free()
	var species: EnemySpecies = Store.Species.lightweight_pool[index]
	var id := String(species.id)
	var count := int(state["kills"].get(id, 0))
	var rank := Store.rank(count)
	_label(profile, tr("SLICE_ENEMY_" + id.to_upper()) if count > 0 else tr("BX_UNKNOWN"), 26)
	var portrait := TextureRect.new()
	portrait.custom_minimum_size.y = 240 if refined_visual else 160
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if count > 0 and species.legacy_sheet != null:
		var atlas := AtlasTexture.new()
		atlas.atlas = species.legacy_sheet
		atlas.region = Rect2(Vector2.ZERO, species.legacy_sheet.get_size() / 2.0)
		portrait.texture = atlas
	profile.add_child(portrait)
	if count == 0:
		_label(profile, tr("BX_DISCOVER_HINT"))
		return
	_label(profile, tr("BX_KILLS") % count)
	_label(profile, tr("BX_LEVEL") % species.catalog_level)
	_label(progression, tr("BX_MASTERY"), 24)
	_label(progression, tr("BX_" + String(Store.Attributes.get(id, "PENDING")).to_upper()))
	for i in Store.Thresholds.size():
		var threshold: int = Store.Thresholds[i]
		var heading := ["BX_STUDIED", "BX_HUNTED", "BX_MASTERED"]
		var stage_kills := Store.stage_progress(count, i)
		_label(progression, ("✓ " if rank > i else ("○ " if rank == i else "× ")) + tr(heading[i]) + " · %d / %d" % [stage_kills, threshold])
		var progress := ProgressBar.new()
		if refined_visual:
			progress.theme_type_variation = &"UpgradeProgress"
			progress.custom_minimum_size.y = 8
			progress.show_percentage = false
		progress.max_value = threshold
		progress.value = stage_kills
		progression.add_child(progress)
		if Store.Attributes.has(id):
			_label(progression, tr("BX_BONUS") % (Store.bonus(id, i + 1) * 100.0))
