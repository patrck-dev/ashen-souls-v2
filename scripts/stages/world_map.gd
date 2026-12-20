extends Control

const PrototypeTheme := preload("res://scripts/ui/prototype_theme.gd")

signal stage_selected(stage: StageDefinition, title_key: String)
signal stage_inspected(index: int)
signal selection_cleared

const BossCatalog := preload("res://scripts/stages/boss_catalog.gd")
const First := preload("res://data/stages/first_stage.tres")
const PathA := preload("res://data/stages/knight_path_a.tres")
const PathB := preload("res://data/stages/knight_path_b.tres")
const Nodes := [
	{"id": "first_stage", "title": "MAP_FIRST", "point": Vector2(310, 270), "stage": First},
	{"id": "knight_path_a", "title": "MAP_PATH_A", "point": Vector2(410, 190), "stage": PathA},
	{"id": "knight_path_b", "title": "MAP_PATH_B", "point": Vector2(520, 120), "stage": PathB},
	{"id": "boss_varkhan", "title": "Varkhan", "point": Vector2(620, 65), "stage": null, "boss_id": "varkhan"},
	{"id":"boss_ghorvak", "title":"Ghorvak", "point":Vector2(460,45), "stage":null, "boss_id":"ghorvak"},
	{"id":"boss_morghast", "title":"Morghast", "point":Vector2(340,45), "stage":null, "boss_id":"morghast"},
	{"id":"boss_zyrax", "title":"Zyrax", "point":Vector2(220,45), "stage":null, "boss_id":"zyrax"},
	{"id":"boss_dolmorr", "title":"Dolmorr", "point":Vector2(100,45), "stage":null, "boss_id":"dolmorr"},
	{"id":"boss_nethrion", "title":"Nethrion", "point":Vector2(80,170), "stage":null, "boss_id":"nethrion"},
	{"id":"boss_aureth", "title":"Aureth", "point":Vector2(80,290), "stage":null, "boss_id":"aureth"},
	{"id":"boss_thal_zerath", "title":"Thal'Zerath", "point":Vector2(200,350), "stage":null, "boss_id":"thal_zerath"},
	{"id":"boss_demon_lord", "title":"Demon Lord", "point":Vector2(320,350), "stage":null, "boss_id":"demon_lord"}
]
const Edges := [Vector2i(0, 1), Vector2i(1, 2), Vector2i(2, 3), Vector2i(3, 4), Vector2i(4, 5), Vector2i(5, 6), Vector2i(6, 7), Vector2i(7, 8), Vector2i(8, 9), Vector2i(9, 10), Vector2i(10, 11)]
var refined_visual := false
var map_zoom := 1.0
var map_offset := Vector2.ZERO
var map_dragging := false
var _map_left_click_pending := false
var _map_press_position := Vector2.ZERO
var completed: Dictionary = {}
var visible_nodes: Dictionary = {}
var permanent_max_energy := 3
var selected_index := -1
var detail: Label
var stage_heading: Label
var node_names: Dictionary = {}
var enter: Button
var node_buttons: Dictionary = {}

func _ready() -> void:
	custom_minimum_size = Vector2(650, 340)
	resized.connect(_layout_nodes)
	if refined_visual:
		clip_contents = true
	visible_nodes[0] = true
	for i in Nodes.size():
		if completed.has(Nodes[i]["id"]):
			visible_nodes[i] = true
	for edge in Edges:
		if completed.has(Nodes[edge.x]["id"]):
			visible_nodes[edge.y] = true
		if completed.has(Nodes[edge.y]["id"]):
			visible_nodes[edge.x] = true
	for index in Nodes.size():
		if not visible_nodes.has(index):
			continue
		var entry: Dictionary = Nodes[index]
		var button := Button.new()
		var point: Vector2 = entry["point"]
		button.position = point - Vector2(28, 28)
		button.custom_minimum_size = Vector2(56, 56)
		button.size = Vector2(56, 56)
		button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		button.toggle_mode = true
		button.add_theme_font_size_override("font_size", 15)
		button.tooltip_text = tr(entry["title"])
		button.accessibility_name = tr(entry["title"])
		button.text = str(index + 1)
		var done := completed.has(entry["id"])
		var boss := entry.has("boss_id")
		for state in ["normal", "hover", "pressed", "focus"]:
			var fill := "#283d34" if done else "#292a30"
			var edge_color := "#83ad8b" if done else "#a68b58"
			if state == "hover" or state == "pressed":
				fill = "#51432e"
				edge_color = "#f4d18b"
			if state == "focus":
				fill = "#00000000"
			if refined_visual:
				if boss and not done and state == "normal":
					fill = "#251e20"
					edge_color = "#a16d65" if _can_enter(entry) else "#665052"
				if state == "pressed":
					fill = "#403421"
					edge_color = "#e5c68b"
			var style := PrototypeTheme.surface(fill, edge_color, 8 if refined_visual and boss else 28)
			style.set_content_margin_all(0)
			style.set_border_width_all(2)
			button.add_theme_stylebox_override(state, style)
		if completed.has(entry["id"]):
			button.text = "✓"
			button.tooltip_text += " · " + tr("MAP_COMPLETE")
		if entry.has("boss_id"):
			button.disabled = false
			button.text = "✓" if done else ("+" if _can_enter(entry) else "×")
			button.tooltip_text = tr(entry["title"]) + " · " + tr("MAP_BOSS_GATE") % [BossCatalog.definition(entry["boss_id"])["minimum_max_energy"], permanent_max_energy]
		if refined_visual:
			button.add_theme_font_size_override("font_size", 20)
			button.add_theme_color_override("font_color", Color("#e5c68b"))
			button.text = str(index + 1) if not boss else ("×" if not _can_enter(entry) else "+")
			var name_label := Label.new()
			name_label.text = tr(entry["title"]) + (" ✓" if done else "")
			name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
			name_label.add_theme_font_size_override("font_size", 13)
			add_child(name_label)
			node_names[index] = name_label
		button.pressed.connect(_inspect.bind(index))
		add_child(button)
		node_buttons[index] = button
	_layout_nodes()

func _layout_nodes() -> void:
	for index in node_buttons:
		var button: Button = node_buttons[index]
		button.position = (_point(index) - button.size * 0.5).round() if refined_visual else _point(index) - button.size * 0.5
		if node_names.has(index):
			var name_label: Label = node_names[index]
			name_label.size = Vector2(110, 24)
			name_label.position = (_point(index) + Vector2(-55, 34)).round()
	queue_redraw()

func _point(index: int) -> Vector2:
	var point: Vector2 = Nodes[index]["point"]
	if refined_visual:
		var scale_factor := minf((size.x - 72.0) / 740.0, (size.y - 72.0) / 420.0)
		return size * 0.5 + (point - Vector2(370, 210)) * scale_factor * map_zoom + map_offset
	return point * size / Vector2(740, 420)

func _inspect(index: int) -> void:
	if not visible_nodes.has(index):
		return
	selected_index = index
	queue_redraw()
	for key in node_buttons:
		node_buttons[key].set_pressed_no_signal(key == index)
	var entry: Dictionary = Nodes[index]
	if detail != null:
		if stage_heading != null:
			stage_heading.text = tr(entry["title"])
			detail.text = ""
		else:
			detail.text = tr(entry["title"]) + "\n\n"
		if entry.has("boss_id"):
			detail.text += tr("MAP_BOSS_GATE") % [BossCatalog.definition(entry["boss_id"])["minimum_max_energy"], permanent_max_energy]
		else:
			detail.text += tr("HERO_KNIGHT_NAME") + "\n" + tr("SLICE_RULES")
			if completed.has(entry["id"]):
				detail.text += "\n\n" + tr("MAP_COMPLETE")
	if detail != null and entry.has("boss_id") and entry["boss_id"] != "varkhan":
		detail.text += "\n\n" + tr("BOSS_PREVIEW")
	if enter != null:
		enter.disabled = not _can_enter(entry)
	stage_inspected.emit(index)

func clear_selection() -> void:
	selected_index = -1
	for button in node_buttons.values():
		button.set_pressed_no_signal(false)
	if enter != null:
		enter.disabled = true
	queue_redraw()
	selection_cleared.emit()

func confirm_selection() -> void:
	_select(selected_index)

func _select(index: int) -> void:
	if not visible_nodes.has(index):
		return
	var entry: Dictionary = Nodes[index]
	if not _can_enter(entry):
		return
	if entry.has("boss_id"):
		var boss_stage := preload("res://data/stages/baseline/knight_path_b.tres").duplicate() as StageDefinition
		boss_stage.id = &"boss_varkhan"
		boss_stage.boss_id = &"varkhan"
		stage_selected.emit(boss_stage, "Varkhan")
	else:
		stage_selected.emit(entry["stage"], entry["title"])

func _can_enter(entry: Dictionary) -> bool:
	if entry.has("boss_id"):
		return entry["boss_id"] == "varkhan" and permanent_max_energy >= int(BossCatalog.definition(entry["boss_id"])["minimum_max_energy"])
	return entry["stage"] != null

func _draw() -> void:
	if refined_visual:
		_draw_refined()
		return
	draw_rect(Rect2(Vector2.ZERO, size), Color("#101214"))
	for radius in [70.0, 140.0, 210.0]:
		draw_arc(size * Vector2(0.42, 0.64), radius, 0.0, TAU, 96, Color("#292722"), 1.0, true)
	for edge in Edges:
		if visible_nodes.has(edge.x) and visible_nodes.has(edge.y):
			draw_line(_point(edge.x), _point(edge.y), Color("#a68b58"), 2.0, true)

func _draw_refined() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("#101416"))
	for edge in Edges:
		if visible_nodes.has(edge.x) and visible_nodes.has(edge.y):
			var color := Color("#bda16b") if completed.has(Nodes[edge.x]["id"]) and completed.has(Nodes[edge.y]["id"]) else Color("#66583e")
			draw_line(_point(edge.x), _point(edge.y), color, 2.0, true)
	if visible_nodes.has(selected_index):
		draw_arc(_point(selected_index), 34.0, 0.0, TAU, 64, Color("#d7b77a"), 1.5, true)

func _gui_input(event: InputEvent) -> void:
	if not refined_visual:
		return
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT or event.button_index == MOUSE_BUTTON_MIDDLE:
			if event.button_index == MOUSE_BUTTON_LEFT:
				if event.pressed:
					_map_left_click_pending = true
					_map_press_position = event.position
				else:
					if _map_left_click_pending and event.position.distance_to(_map_press_position) <= 6.0 and selected_index >= 0:
						clear_selection()
					_map_left_click_pending = false
			map_dragging = event.pressed
			accept_event()
		elif event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
			zoom_map(1.15 if event.button_index == MOUSE_BUTTON_WHEEL_UP else 1.0 / 1.15, event.position)
			accept_event()
	elif event is InputEventMouseMotion and map_dragging:
		if not (event.button_mask & (MOUSE_BUTTON_MASK_LEFT | MOUSE_BUTTON_MASK_MIDDLE)):
			map_dragging = false
			_map_left_click_pending = false
			return
		if _map_left_click_pending and event.position.distance_to(_map_press_position) > 6.0:
			_map_left_click_pending = false
		map_offset += event.relative
		_clamp_map_offset()
		_layout_nodes()
		accept_event()

func zoom_map(factor: float, pivot: Vector2) -> void:
	var previous := map_zoom
	map_zoom = clampf(map_zoom * factor, 0.65, 2.5)
	map_offset = pivot - size * 0.5 - (pivot - size * 0.5 - map_offset) * map_zoom / previous
	_clamp_map_offset()
	_layout_nodes()

func center_map() -> void:
	map_zoom = 1.0
	map_offset = Vector2.ZERO
	_layout_nodes()

func _clamp_map_offset() -> void:
	var limit := size * maxf(0.35, map_zoom * 0.5)
	map_offset = map_offset.clamp(-limit, limit)
