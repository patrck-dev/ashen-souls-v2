extends Node

const Game := preload("res://scripts/vertical_slice.gd")
const Lab := preload("res://scripts/hero_lab.gd")
const Enemy := preload("res://scripts/combat/lightweight_enemy.gd")
const Ledger := preload("res://scripts/stages/run_ledger.gd")
var _failures: int


func _ready() -> void:
	var game := get_parent() as Game
	var before := _saved_files()
	var entry: Button = null
	for child in game._footer.get_children():
		if child is Button and child.text == game.tr("LAB_TITLE"):
			entry = child
			break
	_check(entry != null, "world presents the lab entry")
	if entry == null:
		get_tree().quit(1)
		return
	entry.pressed.emit()
	var lab := game.get_child(game.get_child_count() - 1) as Lab
	_check(lab != null and lab.classes.size() == 14, "F5 menu opens lab with 14 classes")
	if lab == null:
		get_tree().quit(1)
		return
	await get_tree().physics_frame
	var initial_stats := lab._hero.effective_stats()
	lab._select_level(4)
	var upgraded := lab._hero.effective_stats()
	_check(lab._hero.level == 5 and is_equal_approx(upgraded.attack, initial_stats.attack * 1.6)
		and is_equal_approx(upgraded.max_hp, initial_stats.max_hp * 1.8)
		and upgraded.basic_interval == initial_stats.basic_interval
		and upgraded.primary_interval == initial_stats.primary_interval, "level five preserves approved progression")
	lab._select_level(0)
	for index in lab.classes.size():
		lab._select_class(index)
		var basic := await _exercise(lab, false)
		lab._reset()
		var primary := await _exercise(lab, true)
		print("LAB_MATRIX %s basic=%s primary=%s basic_vfx=%s primary_vfx=%s" % [
			lab.protagonist.id, basic.ok, primary.ok, basic.vfx, primary.vfx])
	lab._select_class(9)
	lab._spawn(1)
	_check(lab.enemies.count() == 1, "single spawn through lab control")
	lab._clear_targets()
	_check(lab.enemies.count() == 0, "clear scenario removes targets")
	lab._spawn(lab.group_size)
	_check(lab.enemies.count() == lab.group_size, "group spawn through lab control")
	var point := Vector2(730, 400)
	_check(lab._hero.reposition(point) and lab._hero.ally_target.position == point,
		"lab shares reposition implementation")
	if "--capture-hero-lab" in OS.get_cmdline_user_args():
		await RenderingServer.frame_post_draw
		var shot := get_viewport().get_texture().get_image()
		_check(shot.save_png(OS.get_environment("TEMP").path_join("ashen-hero-lab.png")) == OK, "capture")
	lab.exit_requested.emit()
	await get_tree().process_frame
	_check(game._screen.visible, "return restores world map")
	_check(_saved_files() == before, "lab did not write a save")
	if _failures == 0:
		print("GODOT_SMOKE_OK")
	get_tree().quit(0 if _failures == 0 else 1)


func _exercise(lab: Lab, primary: bool) -> Dictionary:
	await get_tree().physics_frame
	var actor := lab._hero
	var skill := HeroSkill.for_class(actor.config.id) if primary else HeroSkill.basic_for_class(actor.config.id)
	var supporting := primary and skill.action in BattleHero.SUPPORT
	var summoning := primary and skill.action == HeroSkill.Action.SUMMON
	var target: Enemy = null
	lab.enemies.running = false
	_check(not actor.request_action(false), "basic requires a valid target")
	if supporting:
		lab._add_wounded_ally()
	elif not summoning:
		var species := Lab.Catalog.lightweight_pool[0]
		var stats := species.catalog_stats.duplicate() as EnemyStats
		stats.max_hp = 100
		target = lab.enemies.spawn(species, actor.position + Vector2(-33, 0), 1, stats)
		_check(target != null, "prepared target %s" % actor.config.id)
	lab._test_action(primary)
	_check(lab._message.text == "LAB_ACTION_OK", "started %s %s" % [actor.config.id, skill.id])
	var vfx := false
	var pending := 0
	for tick in range(360):
		await get_tree().physics_frame
		vfx = vfx or _has_vfx(lab)
		pending = actor._pulses.size()
		if supporting and actor.applications > 0:
			break
		if summoning and lab._actors.size() > 1:
			break
		var hits := actor.skill_hits if primary else actor.basic_hits
		if hits > 0 and actor._action == null and pending == 0 and lab._shots.is_empty():
			break
	var ok := false
	if supporting:
		var ally := lab._support_dummy
		match skill.action:
			HeroSkill.Action.HEAL:
				ok = ally != null and ally._blessing != null and ally.health.current > ally.health.maximum * 0.55
			HeroSkill.Action.ANTHEM:
				ok = ally != null and ally.effective_basic_interval() < ally.config.attack_interval
			HeroSkill.Action.JUDGMENT:
				ok = ally != null and ally.health.shield > 0.0
	elif summoning:
		ok = lab._actors.size() > 1 and lab._actors.size() <= 3
	else:
		ok = target != null and is_instance_valid(target) and target.current_hp() < 100.0
		if not primary and actor.config.id == &"assassin":
			ok = ok and actor.basic_hits == 2
		if primary and actor.config.id in [&"archer", &"assassin", &"barbarian", &"lancer", &"firemage"]:
			ok = ok and actor.skill_hits > 1
	_check(ok and (actor.basic_hits == 0 if primary else actor.skill_hits == 0), "resolved independently %s" % skill.id)
	_check(actor.basic_left == 0.0 if primary else actor.skill_left == 0.0,
		"other cooldown remains ready after %s" % skill.id)
	_check(vfx or skill.effects.is_empty(), "observed configured VFX %s" % skill.id)
	return {"ok": ok, "vfx": vfx}


func _has_vfx(node: Node) -> bool:
	for child in node.get_children():
		if child is HeroCombatVfx or _has_vfx(child):
			return true
	return false


func _saved_files() -> Dictionary:
	var snapshot := {}
	if DirAccess.dir_exists_absolute(ProjectSettings.globalize_path(Ledger.Directory)):
		for file in DirAccess.get_files_at(Ledger.Directory):
			snapshot[file] = FileAccess.get_file_as_bytes(Ledger.Directory.path_join(file))
	return snapshot


func _check(ok: bool, label: String) -> void:
	if not ok:
		_failures += 1
		push_error(label)
