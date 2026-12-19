extends Node

const Battle := preload("res://scenes/vertical_slice_battle.tscn")
const Ledger := preload("res://scripts/stages/run_ledger.gd")

var _battle: Node
var _screen: CanvasLayer
var _content: VBoxContainer
var _run_id: String
var _result: Dictionary

func _ready() -> void:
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
	_label(tr("SLICE_STAGE"))
	_label(tr("SLICE_RULES"))
	var totals := Ledger.totals()
	_label(tr("SLICE_TOTALS") % [totals["victories"], totals["kills"].values().reduce(func(a, b): return a + b, 0)])
	_button("SLICE_START", _start)

func _start() -> void:
	_screen.queue_free()
	_screen = null
	_run_id = Crypto.new().generate_random_bytes(16).hex_encode()
	_battle = Battle.instantiate()
	_battle.connect("completed", _finish)
	add_child(_battle)

func _finish(result: Dictionary) -> void:
	_result = result
	_battle.queue_free()
	_battle = null
	_show_results()

func _show_results() -> void:
	var saved := Ledger.commit_run(_run_id, _result) == OK
	_panel("COMBAT_VICTORY" if _result["won"] else "COMBAT_DEFEAT")
	_label(tr("SLICE_TIME") % [int(_result["seconds"]) / 60, int(_result["seconds"]) % 60])
	_label(tr("SLICE_WAVES") % [_result["waves"], _result["wave_total"]])
	_label(tr("SLICE_KILLS"))
	for key in _result["kills"]:
		_label("%s: %d" % [String(key).replace("_", " ").capitalize(), _result["kills"][key]])
	_label(tr("SLICE_SOULS"))
	if _result["souls"].is_empty():
		_label("0")
	else:
		for key in _result["souls"]:
			_label("%s: +%d" % [tr(HeroConfig.name_key(StringName(key))), _result["souls"][key]])
	if saved:
		_label(tr("SLICE_SAVED"))
		_button("SLICE_BACK", _show_preparation)
	else:
		_label(tr("SLICE_SAVE_ERROR"))
		_button("SLICE_RETRY", _show_results)
