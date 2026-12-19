extends Node

const Arena := preload("res://scripts/card_sample.gd")
var _failures: int


func _ready() -> void:
	var arena := get_parent() as Arena
	await get_tree().physics_frame
	var cards := arena.cards
	var hud := arena.card_hud
	var cleave := cards.hand[0]
	var aid := cards.hand[1]
	_check(cards.energy == 1 and cards.hand.size() == 2 and hud.hand_row.get_child_count() == 2,
		"configured initial energy and hand")
	var empty := Vector2(330, 510)
	_check(not arena._can_drop_card(0, cleave, empty), "empty area rejects drop")
	_check(not arena._play_card(0, cleave, empty) and cards.energy == 1 and cards.hand.size() == 2,
		"invalid drop preserves hand and energy")
	var hero_point := arena.hero.global_position + Vector2(0, -24)
	_check(not arena._can_drop_card(1, aid, hero_point), "full HP hero rejects aid")
	var species := Arena.Catalog.lightweight_pool[0]
	var enemy := arena.enemies.spawn(species, Vector2(340, 310), 1, species.catalog_stats)
	if enemy == null:
		push_error("Unable to place card fixture")
		get_tree().quit(1)
		return
	var point := enemy.global_position
	_check(arena._can_drop_card(0, cleave, point), "valid enemy target previews")
	var origin := (hud.hand_row.get_child(0) as Control).get_global_rect().get_center()
	await _drag_button(origin, empty, false)
	_check(cards.energy == 1 and cards.hand.size() == 2, "drag cancellation has no cost")
	await _drag_button(origin, point, true)
	_check(cards.energy == 0 and cards.hand.size() == 1 and not enemy.is_targetable() and cards.essence == 1,
		"valid drop resolves damage and consumes once")
	_check(not arena._play_card(0, cleave, point), "stale payload rejected")
	arena._hero.health.take_damage(2.0)
	_check(not arena._play_card(0, aid, hero_point), "insufficient energy rejects healing")
	for index in range(3):
		var next := arena.enemies.spawn(species, Vector2(235 + index * 30, 310), 1, species.catalog_stats)
		if next != null:
			next.receive_damage(999.0)
	_check(cards.energy == 1 and cards.essence == 0, "four real kills generate one energy")
	var hurt := arena._hero.health.current
	_check(arena._play_card(0, aid, hero_point) and arena._hero.health.current > hurt,
		"valid aid resolves healing")
	_check(cards.energy == 0 and cards.hand.is_empty(), "aid consumes its single slot")
	var distinct_offers: Array[int] = []
	var captured := false
	for tick in range(5200):
		await get_tree().physics_frame
		if arena._awaiting_choice and arena.director.wave_index not in distinct_offers:
			var wave := arena.director.wave_index
			distinct_offers.append(wave)
			_check(arena.current_offers.size() == 3 and hud.choice_row.get_child_count() == 3,
				"exactly three options at each of the two intervals")
			var first = hud.choice_row.get_child(0)
			_check(first.back.visible and not first.front.visible and first.disabled,
				"revealing begins with card backs and disables selection")
			await _await_reveal(hud)
			_check(first.front.visible and not first.back.visible and not first.disabled,
				"flip reveals the playable front")
			if "--capture-cards" in OS.get_cmdline_user_args() and not captured:
				captured = true
				await RenderingServer.frame_post_draw
				var shot := get_viewport().get_texture().get_image()
				_check(shot.save_png(OS.get_environment("TEMP").path_join("ashen-cards.png")) == OK,
					"rendered offer screenshot")
			if wave == 0:
				for wait_tick in range(250):
					await get_tree().physics_frame
				var health := arena._hero.health.current
				var count := arena.director.accepted
				_check(arena._selection_holds_combat(), "next wave waits after interval expires")
				for wait_tick in range(30):
					await get_tree().physics_frame
				_check(arena._hero.health.current == health and arena.director.accepted == count,
					"waiting adds no healing or spawn")
				hud.choice_row.get_child(0).pressed.emit()
				await _await_motion(hud)
				_check(cards.hand.size() == 1 and not arena._awaiting_choice,
					"one choice enters hand")
			else:
				while cards.hand.size() < cards.config.hand_limit:
					cards.add_choice(cleave)
				hud.choice_row.get_child(0).pressed.emit()
				await _await_motion(hud)
				_check(arena._awaiting_choice and hud.back.visible, "full hand requires explicit replacement")
				hud.back.pressed.emit()
				_check(arena._awaiting_choice and not hud.back.visible, "replacement can be canceled")
				await _await_reveal(hud)
				hud.choice_row.get_child(0).pressed.emit()
				await _await_motion(hud)
				await _await_reveal(hud)
				hud.choice_row.get_child(0).pressed.emit()
				await _await_motion(hud)
				_check(cards.hand.size() == cards.config.hand_limit and not arena._awaiting_choice,
					"replacement preserves hand capacity and advances")
		if arena._finished:
			break
	_check(distinct_offers == [0, 1] and arena.director.phase == WaveDirector.Phase.COMPLETE,
		"two choices and no offer after final wave")
	_check(cards.energy <= cards.config.energy_limit, "energy cap enforced")
	if _failures == 0:
		print("GODOT_SMOKE_OK")
	get_tree().quit(0 if _failures == 0 else 1)


func _check(condition: bool, label: String) -> void:
	if not condition:
		_failures += 1
		push_error(label)


func _await_reveal(hud: CardHud) -> void:
	for tick in range(90):
		if hud.choice_row.get_child_count() > 0 and not hud.choice_row.get_child(0).disabled:
			break
		await get_tree().process_frame


func _await_motion(hud: CardHud) -> void:
	for tick in range(100):
		if not hud._motion.is_running():
			break
		await get_tree().process_frame


func _drag_button(origin: Vector2, target: Vector2, release: bool) -> void:
	_mouse_button(origin, true)
	var motion := InputEventMouseMotion.new()
	motion.position = target
	motion.global_position = target
	motion.relative = target - origin
	motion.button_mask = MOUSE_BUTTON_MASK_LEFT
	get_viewport().push_input(motion, true)
	var arena := get_parent() as Arena
	_check(arena.card_hud.drop.drag_active, "mouse starts drag from hand")
	await get_tree().process_frame
	var hover := InputEventMouseMotion.new()
	hover.position = target
	hover.global_position = target
	hover.button_mask = MOUSE_BUTTON_MASK_LEFT
	get_viewport().push_input(hover, true)
	await get_tree().process_frame
	if not release:
		var escape := InputEventKey.new()
		escape.keycode = KEY_ESCAPE
		escape.pressed = true
		get_viewport().push_input(escape, true)
	_mouse_button(target, false)


func _mouse_button(point: Vector2, pressed: bool) -> void:
	var click := InputEventMouseButton.new()
	click.position = point
	click.global_position = point
	click.button_index = MOUSE_BUTTON_LEFT
	click.button_mask = MOUSE_BUTTON_MASK_LEFT if pressed else 0
	click.pressed = pressed
	get_viewport().push_input(click, true)
