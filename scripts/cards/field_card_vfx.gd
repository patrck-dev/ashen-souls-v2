class_name FieldCardVfx
extends Node2D
## Each placement sorts by its visible base in the actor layer.

signal drained

const Folder := "res://assets/runtime/cards/card-effects/"
const Fps := 12.0
const PhaseDuration := 0.85
const EndFade := 0.12
const RegionalExtent := 104.0
const SupportExtent := 68.0
const FallHeight := 128.0
const ArrowImpactFirstFrame := 3
const ArrowImpactPivot := Vector2(42, 24)
const ExtentOverrides := {
	"arrow-flight.png": 44.0,
	"arrow-impact.png": 44.0,
	"spear-thrust.png": 60.0,
}
# Frame width, height and occupied frame count from the 7d4ab03 Field Skills Lab.
const Sheets := {
	"acid-splash.png": Vector3i(96, 72, 26),
	"air-burst.png": Vector3i(112, 74, 15),
	"angel-feathers.png": Vector3i(56, 72, 20),
	"arcane-beam.png": Vector3i(168, 64, 8),
	"arcane-burst.png": Vector3i(72, 72, 18),
	"arcane-rain.png": Vector3i(128, 118, 23),
	"arrow-flight.png": Vector3i(51, 15, 8),
	"arrow-impact.png": Vector3i(64, 32, 16),
	"attack-glint.png": Vector3i(48, 48, 10),
	"berserk.png": Vector3i(56, 64, 16),
	"blessed.png": Vector3i(48, 64, 16),
	"bloom-heal.png": Vector3i(56, 64, 21),
	"bone-spike-erupt.png": Vector3i(64, 64, 14),
	"bubble-shield.png": Vector3i(70, 76, 16),
	"buff-arrow.png": Vector3i(40, 48, 12),
	"cloak-shimmer.png": Vector3i(48, 72, 24),
	"cluster-bomb.png": Vector3i(176, 136, 28),
	"crater-impact.png": Vector3i(96, 64, 15),
	"dagger-slash.png": Vector3i(48, 40, 6),
	"dark-mist.png": Vector3i(128, 52, 36),
	"divine-beam.png": Vector3i(48, 96, 18),
	"earth-spike.png": Vector3i(128, 64, 21),
	"energy-shield.png": Vector3i(88, 64, 16),
	"enrage-flare.png": Vector3i(64, 64, 12),
	"fire-nova.png": Vector3i(96, 64, 18),
	"fire-pillar.png": Vector3i(64, 112, 23),
	"fire-tornado.png": Vector3i(48, 80, 16),
	"frost-armor.png": Vector3i(60, 64, 16),
	"grave-rise.png": Vector3i(64, 64, 15),
	"ground-crack-warn.png": Vector3i(84, 56, 15),
	"ground-flames.png": Vector3i(64, 40, 16),
	"ground-slam.png": Vector3i(128, 64, 17),
	"halo-crown.png": Vector3i(44, 50, 24),
	"heal-plus.png": Vector3i(46, 48, 12),
	"holy-explosion.png": Vector3i(112, 112, 17),
	"holy-heal.png": Vector3i(64, 96, 20),
	"holy-nova.png": Vector3i(128, 108, 24),
	"holy-smite.png": Vector3i(80, 120, 13),
	"holy-sword-fall.png": Vector3i(104, 112, 13),
	"lightning-strike.png": Vector3i(96, 128, 16),
	"magic-circle.png": Vector3i(96, 64, 19),
	"mana-shield.png": Vector3i(80, 76, 20),
	"meteor-shadow.png": Vector3i(64, 44, 18),
	"meteor-strike.png": Vector3i(96, 96, 25),
	"music-notes.png": Vector3i(48, 48, 24),
	"nature-cast.png": Vector3i(64, 64, 12),
	"necro-summon-circle.png": Vector3i(96, 80, 17),
	"poison-cloud.png": Vector3i(64, 48, 24),
	"power-up-aura.png": Vector3i(56, 56, 14),
	"rock-shatter.png": Vector3i(64, 56, 17),
	"rune-trap.png": Vector3i(64, 48, 18),
	"sanctuary.png": Vector3i(132, 114, 40),
	"shadow-burst.png": Vector3i(112, 108, 12),
	"shadow-explosion.png": Vector3i(112, 112, 16),
	"shadow-spikes.png": Vector3i(136, 64, 20),
	"shadow-tendrils.png": Vector3i(64, 56, 20),
	"shield-bubble.png": Vector3i(72, 88, 16),
	"shockwave-ring.png": Vector3i(120, 52, 14),
	"shrapnel-blast.png": Vector3i(112, 112, 18),
	"small-explosion.png": Vector3i(64, 64, 13),
	"sonic-boom.png": Vector3i(128, 96, 15),
	"soul-harvest.png": Vector3i(80, 80, 16),
	"spear-thrust.png": Vector3i(72, 32, 9),
	"speed-lines.png": Vector3i(78, 56, 12),
	"spin-slash.png": Vector3i(120, 72, 10),
	"sprout-burst.png": Vector3i(64, 56, 29),
	"storm-field.png": Vector3i(124, 129, 24),
	"thorn-wall.png": Vector3i(128, 70, 24),
	"toxic-explosion.png": Vector3i(128, 96, 22),
	"void-implosion.png": Vector3i(96, 96, 20),
}

## Union of nontransparent pixels across each sheet's playable frames.
## A stable footprint avoids changes in depth as the animation changes frames.
const VisibleBounds := {
	"acid-splash.png": Rect2(2, 1, 94, 71),
	"air-burst.png": Rect2(3, 18, 104, 53),
	"angel-feathers.png": Rect2(3, 5, 50, 67),
	"arcane-beam.png": Rect2(1, 1, 159, 62),
	"arcane-burst.png": Rect2(8, 10, 61, 55),
	"arcane-rain.png": Rect2(12, 8, 100, 105),
	"arrow-flight.png": Rect2(5, 3, 43, 10),
	"arrow-impact.png": Rect2(0, 2, 59, 30),
	"attack-glint.png": Rect2(2, 7, 44, 34),
	"berserk.png": Rect2(6, 8, 44, 55),
	"blessed.png": Rect2(7, 3, 34, 55),
	"bloom-heal.png": Rect2(12, 1, 36, 60),
	"bone-spike-erupt.png": Rect2(2, 4, 61, 56),
	"bubble-shield.png": Rect2(5, 10, 60, 65),
	"buff-arrow.png": Rect2(5, 9, 28, 31),
	"cloak-shimmer.png": Rect2(6, 1, 38, 68),
	"cluster-bomb.png": Rect2(15, 8, 159, 127),
	"crater-impact.png": Rect2(4, 10, 89, 46),
	"dagger-slash.png": Rect2(6, 11, 40, 21),
	"dark-mist.png": Rect2(0, 30, 128, 21),
	"divine-beam.png": Rect2(1, 0, 46, 95),
	"earth-spike.png": Rect2(0, 14, 128, 44),
	"energy-shield.png": Rect2(10, 1, 69, 63),
	"enrage-flare.png": Rect2(4, 4, 57, 59),
	"fire-nova.png": Rect2(0, 19, 93, 40),
	"fire-pillar.png": Rect2(1, 0, 62, 111),
	"fire-tornado.png": Rect2(0, 0, 46, 79),
	"frost-armor.png": Rect2(1, 2, 58, 61),
	"grave-rise.png": Rect2(2, 10, 60, 53),
	"ground-crack-warn.png": Rect2(7, 2, 71, 50),
	"ground-flames.png": Rect2(2, 1, 58, 39),
	"ground-slam.png": Rect2(0, 0, 128, 62),
	"halo-crown.png": Rect2(5, 6, 32, 43),
	"heal-plus.png": Rect2(1, 12, 44, 35),
	"holy-explosion.png": Rect2(13, 7, 90, 99),
	"holy-heal.png": Rect2(3, 15, 58, 80),
	"holy-nova.png": Rect2(14, 8, 103, 97),
	"holy-smite.png": Rect2(8, 0, 64, 118),
	"holy-sword-fall.png": Rect2(6, 1, 92, 111),
	"lightning-strike.png": Rect2(5, 1, 83, 124),
	"magic-circle.png": Rect2(3, 0, 91, 63),
	"mana-shield.png": Rect2(5, 23, 71, 51),
	"meteor-shadow.png": Rect2(3, 4, 59, 36),
	"meteor-strike.png": Rect2(2, 0, 94, 95),
	"music-notes.png": Rect2(10, 6, 29, 34),
	"nature-cast.png": Rect2(4, 8, 55, 54),
	"necro-summon-circle.png": Rect2(3, 1, 91, 78),
	"poison-cloud.png": Rect2(0, 1, 64, 47),
	"power-up-aura.png": Rect2(3, 0, 51, 56),
	"rock-shatter.png": Rect2(1, 12, 62, 40),
	"rune-trap.png": Rect2(9, 0, 45, 46),
	"sanctuary.png": Rect2(11, 20, 110, 89),
	"shadow-burst.png": Rect2(12, 10, 86, 84),
	"shadow-explosion.png": Rect2(9, 14, 94, 86),
	"shadow-spikes.png": Rect2(7, 15, 119, 47),
	"shadow-tendrils.png": Rect2(5, 4, 51, 51),
	"shield-bubble.png": Rect2(1, 2, 70, 83),
	"shockwave-ring.png": Rect2(6, 4, 109, 46),
	"shrapnel-blast.png": Rect2(6, 17, 102, 89),
	"small-explosion.png": Rect2(0, 0, 63, 63),
	"sonic-boom.png": Rect2(16, 15, 95, 65),
	"soul-harvest.png": Rect2(8, 5, 63, 66),
	"spear-thrust.png": Rect2(0, 5, 72, 24),
	"speed-lines.png": Rect2(4, 8, 71, 42),
	"spin-slash.png": Rect2(22, 17, 80, 43),
	"sprout-burst.png": Rect2(18, 17, 28, 33),
	"storm-field.png": Rect2(6, 4, 114, 120),
	"thorn-wall.png": Rect2(5, 10, 118, 54),
	"toxic-explosion.png": Rect2(4, 28, 119, 67),
	"void-implosion.png": Rect2(9, 10, 79, 79),
}

class Clip extends Sprite2D:
	var frame_size: Vector2
	var columns: int
	var first_frame: int
	var frames: int
	var point: Vector2
	var regional_positions: PackedVector2Array
	var follow: Node2D
	var tracks_actor: bool
	var playback_duration: float
	var animation_end: float
	var elapsed: float
	var falling: bool
	var marker: int

var _textures: Dictionary[String, Texture2D] = {}
var _clips: Array[Clip] = []
var _next_marker := 0


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	y_sort_enabled = true
	material = preload("res://scripts/cards/field_card_vfx_material.tres")


func mark_active_area(area: FieldCardArea) -> FieldCardAimIndicator:
	var indicator := FieldCardAimIndicator.new()
	indicator.z_index = -1
	indicator.fill = Color(0.9, 0.12, 0.12, 0.12)
	add_child(indicator)
	indicator.present(area)
	return indicator


func cast(card: FieldCard, area: FieldCardArea, heroes: Array[BattleHero], tower: Node2D,
		priority: BattleHero, summons: PackedVector2Array, phase: float) -> void:
	if card.id == &"archer_card_3":
		return
	for effect in card.effects:
		if int(effect.get("wave_count", 1)) > 1:
			_cast_damage_waves(card, area, effect, phase)
			return
	var support := card.arena_percent == 0
	var point_count := ceili(card.arena_percent / 10.0)
	var points := area.distributed_points(point_count, phase)
	var layouts: Array[PackedVector2Array] = []
	if card.activation == FieldCard.Activation.RANDOM:
		for step in ceili(card.reference_duration_seconds / PhaseDuration):
			layouts.append(area.distributed_points(point_count, phase + step * 0.77))
	for index in card.vfx.size():
		var spec := card.vfx[index]
		var path := String(spec.path).get_file()
		var window := card.reference_duration_seconds
		var delay := float(spec.get("start_delay_seconds", 0.0))
		if card.id == &"alchemist_card_3" and index == 0:
			_add(spec, area.center, null, 0.65, 0.0, SupportExtent)
			continue
		if card.id == &"lancer_card_5":
			window = 1.2
		if card.id == &"mage_card_3" and index > 0:
			delay += 0.255
		if path in ["meteor-strike.png", "rock-shatter.png"]:
			delay += 0.35
		if support:
			for hero in heroes:
				var duration := 4.0 if card.id == &"guardian_card_4" and hero != priority else window
				_add(spec, hero.global_position, hero, duration, delay, SupportExtent)
			if &"tower" in card.field_targets:
				_add(spec, tower.global_position, tower, window, delay, SupportExtent)
			continue
		var at_summons := path in ["grave-rise.png", "necro-summon-circle.png"]
		var placements := summons if at_summons else points
		for placement in placements.size():
			var radial := placement * PI / 3.0 if spec.get("variable_radial_rotation", false) else 0.0
			var offset := delay + placement * 0.045
			var duration := minf(window, 1.35) if at_summons else maxf(0.0, window - offset)
			var regional_positions := PackedVector2Array()
			if not at_summons:
				for layout in layouts:
					regional_positions.append(layout[placement])
			_add(spec, placements[placement], null, duration, offset, RegionalExtent, radial, 0, regional_positions)
		if card.id in [&"druid_card_3", &"druid_card_5", &"necromancer_card_3", &"paladin_card_5"] and path != "divine-beam.png":
			for hero in heroes:
				if card.id != &"druid_card_3" or area.contains(hero.global_position):
					_add(spec, hero.global_position, hero, window, delay, SupportExtent)


func _cast_damage_waves(card: FieldCard, area: FieldCardArea, effect: Dictionary, phase: float) -> void:
	var interval := float(effect.wave_interval_seconds)
	for wave in int(effect.wave_count):
		var impact := float(effect.first_wave_seconds) + wave * interval
		var points := area.distributed_points(ceili(card.arena_percent / 10.0), phase + wave * 0.77)
		for spec in card.vfx:
			var path := String(spec.path).get_file()
			var lead := 0.0
			if spec.get("motion", "") == "vertical_fall" or path == "arrow-impact.png":
				lead = interval * 0.72
			elif path == "meteor-shadow.png":
				lead = 0.35
			elif path == "magic-circle.png" and card.id == &"mage_card_3":
				lead = 0.255
			for index in points.size():
				var start := maxf(0.0, impact - lead)
				var span := minf(interval, card.reference_duration_seconds - start)
				if path == "meteor-shadow.png":
					span = minf(span, lead + 0.04)
				_add(spec, points[index], null, span, start, RegionalExtent, 0.0, 0, PackedVector2Array(), interval, true)


func trap_marker(card: FieldCard, point: Vector2, duration: float) -> int:
	_next_marker += 1
	_add(card.vfx[0], point, null, duration, 0.0, SupportExtent, 0.0, _next_marker)
	return _next_marker


func trap_impact(card: FieldCard, point: Vector2) -> void:
	_add(card.vfx[1], point, null, 0.65, 0.0, RegionalExtent, 0.0, 0, PackedVector2Array(), PhaseDuration, true)


func finish_marker(marker: int) -> void:
	for clip in _clips:
		if clip.marker == marker:
			_finish_cycle(clip)
			return


func _add(spec: Dictionary, point: Vector2, follow: Node2D, duration: float, delay: float,
		extent: float, radial := 0.0, marker := 0, regional_positions := PackedVector2Array(),
		phase_duration := PhaseDuration, single_cycle := false) -> void:
	var path := String(spec.path).get_file()
	var grid: Vector3i = Sheets.get(path, Vector3i.ZERO)
	if grid == Vector3i.ZERO or duration <= 0.0:
		return
	if not _textures.has(path):
		_textures[path] = load(Folder + path) as Texture2D
	var texture := _textures[path]
	if texture == null:
		return
	var falling: bool = spec.get("motion", "") == "vertical_fall"
	var landing := path == "arrow-impact.png"
	if falling or landing:
		var flight_time := phase_duration * 0.72
		# The impact sheet opens with a horizontal approach already supplied by the falling flight.
		var first_frame := ArrowImpactFirstFrame if landing else 0
		var waves := 1 if single_cycle else maxi(1, ceili(duration / phase_duration - 0.000001))
		for wave in waves:
			var anchor := point
			if not regional_positions.is_empty():
				anchor = regional_positions[mini(wave, regional_positions.size() - 1)]
			var start := delay + wave * phase_duration + (flight_time if landing else 0.0)
			var playback := flight_time if falling else (grid.z - first_frame) / Fps
			_create_clip(texture, grid, spec, anchor, follow, start, extent, radial, marker,
				PackedVector2Array(), playback, 1, falling, first_frame)
		return
	var playback := grid.z / Fps
	var cycles := 1 if single_cycle else maxi(1, ceili(duration / playback - 0.000001))
	_create_clip(texture, grid, spec, point, follow, delay, extent, radial, marker,
		regional_positions, playback, cycles, false)


func _create_clip(texture: Texture2D, grid: Vector3i, spec: Dictionary, point: Vector2, follow: Node2D,
		delay: float, extent: float, radial: float, marker: int, regional_positions: PackedVector2Array,
		playback: float, cycles: int, falling: bool, first_frame := 0) -> void:
	var clip := Clip.new()
	clip.texture = texture
	clip.use_parent_material = true
	clip.region_enabled = true
	clip.region_filter_clip_enabled = true
	clip.frame_size = Vector2(grid.x, grid.y)
	clip.columns = texture.get_width() / grid.x
	clip.first_frame = first_frame
	clip.frames = grid.z - first_frame
	clip.point = point
	clip.regional_positions = regional_positions
	clip.follow = follow
	clip.tracks_actor = follow != null
	clip.rotation = deg_to_rad(float(spec.get("rotation_degrees", 0.0))) + radial
	var path := String(spec.path).get_file()
	var world_extent := float(ExtentOverrides.get(path, extent))
	var fit := world_extent / maxf(clip.frame_size.x, clip.frame_size.y)
	clip.scale = Vector2.ONE * fit
	var bounds: Rect2 = VisibleBounds[path]
	clip.offset = _base_offset(bounds, clip.frame_size, clip.rotation)
	if path == "arrow-impact.png":
		clip.offset = clip.frame_size * 0.5 - ArrowImpactPivot
	clip.playback_duration = maxf(0.001, playback)
	clip.animation_end = clip.playback_duration * cycles
	clip.elapsed = -delay
	clip.falling = falling
	# The material uses the vertex tint as a per-placement silver recolor flag.
	clip.self_modulate = Color(0.0, 1.0, 1.0) if spec.get("experimental_recolor", false) else Color.WHITE
	clip.marker = marker
	_clips.append(clip)
	add_child(clip)
	_update_clip(clip)


func _base_offset(bounds: Rect2, frame_size: Vector2, angle: float) -> Vector2:
	var center := (bounds.get_center() - frame_size * 0.5).rotated(angle)
	var height := absf(sin(angle)) * bounds.size.x + absf(cos(angle)) * bounds.size.y
	return (-center - Vector2(0.0, height * 0.5)).rotated(-angle)


func advance(delta: float) -> void:
	if _clips.is_empty():
		return
	for index in range(_clips.size() - 1, -1, -1):
		var clip := _clips[index]
		if clip.tracks_actor and (not is_instance_valid(clip.follow) or not clip.follow.is_visible_in_tree()):
			if clip.elapsed < 0.0:
				_remove_clip(index)
				continue
			clip.point = clip.global_position
			clip.follow = null
			clip.tracks_actor = false
			_finish_cycle(clip)
		clip.elapsed += delta
		if clip.elapsed >= clip.animation_end + EndFade:
			_remove_clip(index)
		else:
			_update_clip(clip)


func clear() -> void:
	for index in range(_clips.size() - 1, -1, -1):
		_remove_clip(index)


func has_animations() -> bool:
	return not _clips.is_empty()


func finish_started() -> void:
	for index in range(_clips.size() - 1, -1, -1):
		var clip := _clips[index]
		if clip.elapsed < 0.0:
			_remove_clip(index)
		else:
			_finish_cycle(clip)


func _finish_cycle(clip: Clip) -> void:
	var cycle_end := (floori(clip.elapsed / clip.playback_duration) + 1) * clip.playback_duration
	clip.animation_end = minf(clip.animation_end, cycle_end)


func _remove_clip(index: int) -> void:
	var clip := _clips[index]
	_clips.remove_at(index)
	clip.hide()
	clip.queue_free()
	if _clips.is_empty():
		drained.emit()


func _update_clip(clip: Clip) -> void:
	if clip.elapsed < 0.0:
		clip.hide()
		return
	var point := clip.follow.global_position if is_instance_valid(clip.follow) else clip.point
	var playback_time := minf(clip.elapsed, clip.animation_end - 0.000001)
	var cycle := floori(playback_time / clip.playback_duration)
	if not clip.regional_positions.is_empty():
		var step := mini(cycle, clip.regional_positions.size() - 1)
		point = clip.regional_positions[step]
	var phase := fposmod(playback_time, clip.playback_duration) / clip.playback_duration
	if clip.falling:
		point.y -= FallHeight * (1.0 - phase * phase)
	clip.global_position = point
	var frame := clip.first_frame + mini(floori(phase * clip.frames), clip.frames - 1)
	var frame_cell := Vector2(frame % clip.columns, floori(float(frame) / clip.columns))
	clip.region_rect = Rect2(frame_cell * clip.frame_size, clip.frame_size)
	clip.modulate.a = 1.0 - clampf((clip.elapsed - clip.animation_end) / EndFade, 0.0, 1.0)
	clip.show()
