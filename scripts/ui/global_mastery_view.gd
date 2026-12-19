extends VBoxContainer

const Store := preload("res://scripts/stages/global_mastery.gd")
const PrototypeTheme := preload("res://scripts/ui/prototype_theme.gd")
var refined_visual := false
var state: Dictionary
var selected := 0
var graph: Control
var summary: Label
var detail: Label
var buy: Button
var nodes: Array[Button] = []

func _ready() -> void:
	summary = Label.new()
	add_child(summary)
	if refined_visual:
		add_theme_constant_override("separation", 12)
		summary.add_theme_font_size_override("font_size", 16)
	var layout := HBoxContainer.new()
	layout.size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_child(layout)
	graph = Control.new()
	graph.custom_minimum_size = Vector2(420, 340) if refined_visual else Vector2(600, 340)
	graph.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if refined_visual:
		layout.add_theme_constant_override("separation", 12)
		var frame := PanelContainer.new()
		frame.theme_type_variation = &"DetailPanel"
		frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		layout.add_child(frame)
		frame.add_child(graph)
	else:
		layout.add_child(graph)
	graph.draw.connect(_draw_graph)
	graph.resized.connect(_position_nodes)
	var panel := PanelContainer.new()
	panel.custom_minimum_size.x = 280 if refined_visual else 300
	if refined_visual:
		panel.theme_type_variation = &"DetailPanel"
	layout.add_child(panel)
	var side := VBoxContainer.new()
	panel.add_child(side)
	if refined_visual:
		side.add_theme_constant_override("separation", 14)
		var heading := Label.new()
		heading.text = tr("GM_TITLE")
		heading.add_theme_font_size_override("font_size", 20)
		side.add_child(heading)
	detail = Label.new()
	detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	detail.size_flags_vertical = Control.SIZE_EXPAND_FILL
	side.add_child(detail)
	buy = Button.new()
	buy.text = tr("GM_BUY")
	buy.pressed.connect(_purchase)
	side.add_child(buy)
	if refined_visual:
		buy.custom_minimum_size.y = 40
		buy.add_theme_font_size_override("font_size", 14)
		var legend := Label.new()
		legend.text = tr("GM_LEGEND")
		legend.add_theme_font_size_override("font_size", 13)
		add_child(legend)
	for i in Store.Nodes.size():
		var button := Button.new()
		button.custom_minimum_size = Vector2(54,54)
		button.size = Vector2(54,54)
		button.toggle_mode = true
		button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		button.pressed.connect(_select.bind(i))
		graph.add_child(button)
		nodes.append(button)
	_refresh()

func _position_nodes() -> void:
	for i in nodes.size():
		var point: Vector2 = Store.Nodes[i]["point"]
		nodes[i].position = graph.size * point - nodes[i].size * 0.5
	graph.queue_redraw()

func _draw_graph() -> void:
	var center := graph.size * Vector2(0.5,0.5)
	graph.draw_circle(center, 20, Color("#a68b58"))
	for node in Store.Nodes:
		var origin := center
		for parent in Store.Nodes:
			if parent["id"] == node["parent"]:
				origin = graph.size * parent["point"]
		graph.draw_line(origin, graph.size * node["point"], Color(node["color"]), 2.0, true)

func _select(index: int) -> void:
	selected = index
	_refresh()

func _refresh() -> void:
	state = Store.snapshot()
	summary.text = tr("GM_SUMMARY") % [state["balance"], state["hand"], state["energy"], state["essence"]]
	for i in nodes.size():
		var node: Dictionary = Store.Nodes[i]
		var button := nodes[i]
		var owned: bool = state["owned"].has(node["id"])
		button.text = "✓" if owned else ("+" if Store.available(node,state) else "×")
		button.tooltip_text = _node_title(node)
		for mode in ["normal","hover","pressed"]:
			var fill := "#283d34" if owned else "#252525"
			if mode != "normal":
				fill = "#51432e"
			var style := PrototypeTheme.surface(fill, node["color"], 27)
			if refined_visual:
				style.set_border_width_all(1 if mode == "normal" else 2)
			style.set_content_margin_all(0)
			button.add_theme_stylebox_override(mode, style)
		button.set_pressed_no_signal(i == selected)
	var entry: Dictionary = Store.Nodes[selected]
	detail.text = _node_title(entry) + "\n\n" + tr("GM_COST") % entry["cost"]
	if refined_visual:
		detail.text += "\n\n" + tr("GM_OWNED" if state["owned"].has(entry["id"]) else ("GM_AVAILABLE" if Store.available(entry, state) else "GM_LOCKED"))
	buy.disabled = not Store.available(entry,state) or int(state["balance"]) < int(entry["cost"])
	_position_nodes()

func _purchase() -> void:
	var err := Store.purchase(Store.Nodes[selected]["id"])
	_refresh()
	if err != OK:
		detail.text += "\n" + tr("MASTERY_ERROR")

func _node_title(node: Dictionary) -> String:
	if String(node["id"]).begins_with("energy_"):
		return tr("GM_ENERGY")
	return tr("GM_" + String(node["id"]).to_upper())
