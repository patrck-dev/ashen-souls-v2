extends SceneTree

const Game := preload("res://scenes/vertical_slice.tscn")
const DesignLab := preload("res://scenes/ui/design_system_lab.tscn")
var failures := 0
var evidence := ""
var prefix := ""

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	evidence = args[0]
	prefix = args[1]
	var locale := "pt_BR" if prefix.begins_with("pt_BR-") else "en"
	TranslationServer.set_locale(locale)
	var width := int(prefix.get_slice("-", 1))
	var expected_size := Vector2i(width, width * 9 / 16)
	root.size = expected_size
	await _settle()
	_check(root.size == expected_size, "requested window size: " + str(root.size))
	var game := Game.instantiate()
	root.add_child(game)
	await _settle()
	var world: Node = game._content.get_child(0).get_child(0)
	_check(world.selected_index == 0, "initial stage")
	var first: Button = world.node_buttons[0]
	await _click(first)
	await _capture("world")
	await _click(world.enter)
	_check(game._back_action.is_valid(), "preparation back action")
	_check(game._selected_stage != null and game._selected_stage.id == &"first_stage", "stage selection")
	if game._selected_stage == null:
		quit(1)
		return
	await _settle()
	_bounds(game._footer, "preparation footer")
	await _capture("preparation")
	await _key(KEY_ESCAPE)
	_check(not game._back_action.is_valid(), "Escape returns from preparation")
	if not args.has("--legacy-ui"):
		for key in ["Collection", "Heroes", "Mastery", "Bestiary", "Relics"]:
			var tab: Button = game._screen.find_child(key, true, false)
			await _click(tab)
			_check(game._back_action.is_valid(), key + " opens")
			await _key(KEY_ESCAPE)
			_check(not game._back_action.is_valid(), key + " returns")
		await _key(KEY_TAB)
		_check(root.gui_get_focus_owner() != null, "Tab focus")
		_bounds(game._screen.get_child(0), "shell")
	var lab_button: Button = game._footer.get_child(0)
	await _click(lab_button)
	_check(not game._screen.visible, "Hero Lab opens")
	var lab: Node = game.get_child(game.get_child_count() - 1)
	var exit_button := _button(lab, "LAB_EXIT")
	if exit_button != null:
		_bounds(exit_button.get_parent(), "Hero Lab controls")
		await _capture("hero-lab")
		await _click(exit_button)
		_check(game._screen.visible, "Hero Lab returns")
	else:
		_check(false, "Hero Lab exit exists")
	game.free()
	var design := DesignLab.instantiate()
	root.add_child(design)
	await _settle()
	var scroll: ScrollContainer = design.get_node("Margin/Scroll")
	var select: OptionButton = design.find_child("Selector")
	var expected_label := "Todos" if locale == "pt_BR" else "All"
	_check(select.tr("UI_LAB_ALL") == expected_label, "translated component label")
	_check(scroll.get_h_scroll_bar().max_value <= scroll.get_h_scroll_bar().page + 1, "no horizontal scroll")
	await _capture("design-system")
	scroll.ensure_control_visible(select)
	await _settle()
	await _click(select)
	_check(select.get_popup().visible, "select popup opens")
	await _capture("select")
	await _key(KEY_ESCAPE)
	_check(not select.get_popup().visible, "Escape closes select")
	print("UI_FOUNDATION ", prefix, " window=", root.size, " failures=", failures)
	quit(int(failures > 0))

func _button(node: Node, key: String) -> Button:
	if node is Button and node.text == key:
		return node
	for child in node.get_children():
		var match_button := _button(child, key)
		if match_button != null:
			return match_button
	return null

func _check(ok: bool, check: String) -> void:
	if not ok:
		failures += 1
		push_error(check)

func _bounds(control: Control, title: String) -> void:
	_check(root.get_visible_rect().grow(1).encloses(control.get_global_rect()), title + " exceeds viewport: " + str(control.get_global_rect()))

func _settle() -> void:
	await process_frame
	await process_frame

func _capture(name: String) -> void:
	await create_timer(0.3).timeout
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	_check(image != null and image.save_png(evidence.path_join(prefix + "-" + name + ".png")) == OK, "capture " + name)

func _click(control: Control) -> void:
	var point: Vector2 = control.get_global_transform_with_canvas() * (control.size * 0.5)
	var motion := InputEventMouseMotion.new()
	motion.position = point
	root.push_input(motion, true)
	for pressed in [true, false]:
		var event := InputEventMouseButton.new()
		event.position = point
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = pressed
		root.push_input(event, true)
	await _settle()

func _key(keycode: Key) -> void:
	for pressed in [true, false]:
		var event := InputEventKey.new()
		event.keycode = keycode
		event.pressed = pressed
		root.push_input(event, true)
	await _settle()
