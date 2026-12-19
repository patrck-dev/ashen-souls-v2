extends Control

signal stage_selected(stage: StageDefinition, title_key: String)

const First := preload("res://data/stages/first_stage.tres")
const PathA := preload("res://data/stages/knight_path_a.tres")
const PathB := preload("res://data/stages/knight_path_b.tres")
const Nodes := [
	{"id": "first_stage", "title": "MAP_FIRST", "point": Vector2(100, 170), "stage": First},
	{"id": "knight_path_a", "title": "MAP_PATH_A", "point": Vector2(320, 70), "stage": PathA},
	{"id": "knight_path_b", "title": "MAP_PATH_B", "point": Vector2(540, 170), "stage": PathB},
	{"id": "boss_gate", "title": "MAP_BOSS", "point": Vector2(760, 70), "stage": null, "minimum_max_energy": 4}
]
const Edges := [Vector2i(0, 1), Vector2i(1, 2), Vector2i(2, 3)]
var completed: Dictionary = {}
var visible_nodes: Dictionary = {}
var permanent_max_energy := 3

func _ready() -> void:
	custom_minimum_size = Vector2(860, 300)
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
		button.position = point - Vector2(90, 30)
		button.size = Vector2(180, 60)
		button.text = tr(entry["title"])
		if completed.has(entry["id"]):
			button.text += "\n" + tr("MAP_COMPLETE")
		if entry["stage"] == null:
			button.disabled = true
			button.text += "\n" + tr("MAP_LOCKED")
			button.tooltip_text = tr("MAP_BOSS_GATE") % [entry["minimum_max_energy"], permanent_max_energy]
		else:
			button.pressed.connect(_select.bind(index))
		add_child(button)
	queue_redraw()

func _select(index: int) -> void:
	if not visible_nodes.has(index):
		return
	var entry: Dictionary = Nodes[index]
	if entry["stage"] != null:
		stage_selected.emit(entry["stage"], entry["title"])

func _draw() -> void:
	for edge in Edges:
		if visible_nodes.has(edge.x) and visible_nodes.has(edge.y):
			draw_line(Nodes[edge.x]["point"], Nodes[edge.y]["point"], Color("#a68b58"), 2.0, true)
