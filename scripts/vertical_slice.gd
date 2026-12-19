extends Node

const Battle := preload("res://scenes/vertical_slice_battle.tscn")
const Ledger := preload("res://scripts/stages/run_ledger.gd")

const WorldMap := preload("res://scripts/stages/world_map.gd")
var _selected_stage: StageDefinition
var _selected_title: String

var _battle: Node
var _screen: CanvasLayer
var _content: VBoxContainer
var _run_id: String
var _result: Dictionary

func _ready() -> void:
	_show_map()

func _show_map() -> void:
	_panel("MAP_TITLE")
	var world := WorldMap.new()
	world.completed = Ledger.totals()["completed"]
	world.stage_selected.connect(_select_stage)
	_content.add_child(world)

func _select_stage(definition: StageDefinition, title_key: String) -> void:
	_selected_stage = definition
	_selected_title = title_key
	_show_preparation()

func _panel(title_key: String) -> void:
	if is_instance_valid(_screen):
		_screen.queue_free()
	_screen = CanvasLayer.new()
	_screen.layer = 20
	add_child(_screen)
	var background := ColorRect.new()
	background.color = Color("#141b26")
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_screen.add_child(background)
	var center := CenterContainer.new()
	background.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_content = VBoxContainer.new()
	_content.custom_minimum_size.x = 420
	_content.add_theme_constant_override("separation", 12)
	center.add_child(_content)
	_label(tr(title_key), 32)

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
	_content.add_child(button)

func _show_preparation() -> void:
	_panel("SLICE_PREP")
	_label(tr(_selected_title) + " · " + tr("HERO_KNIGHT_NAME"))
	_label(tr("SLICE_RULES"))
	var totals := Ledger.totals()
	var kill_total := 0
	for count in totals["kills"].values():
		kill_total += int(count)
	_label(tr("SLICE_TOTALS") % [totals["victories"], kill_total])
	for key in totals["souls"]:
		_label("%s: %d" % [tr(HeroConfig.name_key(StringName(key))), totals["souls"][key]])
	_button("SLICE_START", _start)
	_button("MAP_BACK", _show_map)

func _start() -> void:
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
