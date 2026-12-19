extends Control

const PrototypeTheme := preload("res://scripts/ui/prototype_theme.gd")

signal stage_selected(stage: StageDefinition, title_key: String)

const BossCatalog := preload("res://scripts/stages/boss_catalog.gd")
const First := preload("res://data/stages/first_stage.tres")
const PathA := preload("res://data/stages/knight_path_a.tres")
const PathB := preload("res://data/stages/knight_path_b.tres")
const Nodes := [
	{"id": "first_stage", "title": "MAP_FIRST", "point": Vector2(310, 270), "stage": First},
	{"id": "knight_path_a", "title": "MAP_PATH_A", "point": Vector2(410, 190), "stage": PathA},
	{"id": "knight_path_b", "title": "MAP_PATH_B", "point": Vector2(520, 120), "stage": PathB},
	{"id": "boss_gate", "title": "MAP_BOSS", "point": Vector2(650, 65), "stage": null, "boss_id": "varkhan"}
]
const Edges := [Vector2i(0, 1), Vector2i(1, 2), Vector2i(2, 3)]
var completed: Dictionary = {}
var visible_nodes: Dictionary = {}
var permanent_max_energy := 3
var selected_index := -1
var detail: Label
var enter: Button
var node_buttons: Dictionary = {}

func _ready() -> void:
	custom_minimum_size = Vector2(650, 340)
	resized.connect(_layout_nodes)
	visible_nodes[0] = true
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
		for state in ["normal", "hover", "pressed", "focus"]:
			var fill := "#283d34" if done else "#292a30"
			var edge_color := "#83ad8b" if done else "#a68b58"
			if state == "hover" or state == "pressed":
				fill = "#51432e"
				edge_color = "#f4d18b"
			if state == "focus":
				fill = "#00000000"
			var style := PrototypeTheme.surface(fill, edge_color, 28)
			style.set_content_margin_all(0)
			style.set_border_width_all(2)
			button.add_theme_stylebox_override(state, style)
		if completed.has(entry["id"]):
			button.text = "✓"
			button.tooltip_text += " · " + tr("MAP_COMPLETE")
		if entry.has("boss_id"):
			button.disabled = false
			button.text = "×"
			button.tooltip_text = "Varkhan · " + tr("MAP_BOSS_GATE") % [BossCatalog.definition(entry["boss_id"])["minimum_max_energy"], permanent_max_energy]
		button.pressed.connect(_inspect.bind(index))
		add_child(button)
		node_buttons[index] = button
	_layout_nodes()

func _layout_nodes() -> void:
	for index in node_buttons:
		var button: Button = node_buttons[index]
		button.position = _point(index) - button.size * 0.5
	queue_redraw()

func _point(index: int) -> Vector2:
	var point: Vector2 = Nodes[index]["point"]
	return point * size / Vector2(740, 420)

func _inspect(index: int) -> void:
	if not visible_nodes.has(index):
		return
	selected_index = index
	for key in node_buttons:
		node_buttons[key].set_pressed_no_signal(key == index)
	var entry: Dictionary = Nodes[index]
	if detail != null:
		detail.text = tr(entry["title"]) + "\n\n"
		if entry.has("boss_id"):
			detail.text += "Varkhan\n" + tr("MAP_BOSS_GATE") % [BossCatalog.definition(entry["boss_id"])["minimum_max_energy"], permanent_max_energy]
		else:
			detail.text += tr("HERO_KNIGHT_NAME") + "\n" + tr("SLICE_RULES")
			if completed.has(entry["id"]):
				detail.text += "\n\n" + tr("MAP_COMPLETE")
	if enter != null:
		enter.disabled = not _can_enter(entry)

func confirm_selection() -> void:
	_select(selected_index)

func _select(index: int) -> void:
	if not visible_nodes.has(index):
		return
	var entry: Dictionary = Nodes[index]
	if not _can_enter(entry):
		return
	if entry.has("boss_id"):
		var boss_stage := PathB.duplicate() as StageDefinition
		boss_stage.id = &"boss_varkhan"
		boss_stage.boss_id = &"varkhan"
		stage_selected.emit(boss_stage, "Varkhan")
	else:
		stage_selected.emit(entry["stage"], entry["title"])

func _can_enter(entry: Dictionary) -> bool:
	if entry.has("boss_id"):
		return permanent_max_energy >= int(BossCatalog.definition(entry["boss_id"])["minimum_max_energy"])
	return entry["stage"] != null

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("#101214"))
	for radius in [70.0, 140.0, 210.0]:
		draw_arc(size * Vector2(0.42, 0.64), radius, 0.0, TAU, 96, Color("#292722"), 1.0, true)
	for edge in Edges:
		if visible_nodes.has(edge.x) and visible_nodes.has(edge.y):
			draw_line(_point(edge.x), _point(edge.y), Color("#a68b58"), 2.0, true)
