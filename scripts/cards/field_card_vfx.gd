class_name FieldCardVfx
extends Node2D
## Draws all placements in one canvas item. No visual placement applies gameplay damage.

const Folder := "res://assets/runtime/cards/card-effects/"
const Fps := 12.0
const PhaseDuration := 0.85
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

class Clip:
	var texture: Texture2D
	var frame_size: Vector2
	var columns: int
	var frames: int
	var point: Vector2
	var regional_positions: PackedVector2Array
	var follow: Node2D
	var tracks_actor: bool
	var angle: float
	var size: Vector2
	var lifetime: float
	var elapsed: float
	var phase_duration: float
	var ground: bool
	var falling: bool
	var landing: bool
	var tint: bool
	var marker: int

var _textures: Dictionary[String, Texture2D] = {}
var _clips: Array[Clip] = []
var _next_marker := 0


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	z_index = 3
	material = preload("res://scripts/cards/field_card_vfx_material.tres")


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
	var ratio := area.bounds.size.x / 480.0
	for index in card.vfx.size():
		var spec := card.vfx[index]
		var path := String(spec.path).get_file()
		var window := card.reference_duration_seconds
		var delay := float(spec.get("start_delay_seconds", 0.0))
		if card.id == &"alchemist_card_3" and index == 0:
			_add(spec, area.center, null, 0.65, 0.0, 65.0 * ratio)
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
				_add(spec, hero.global_position, hero, duration, delay, 65.0 * ratio)
			if &"tower" in card.field_targets:
				_add(spec, tower.global_position, tower, window, delay, 65.0 * ratio)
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
			_add(spec, placements[placement], null, duration, offset, 100.0 * ratio, radial, 0, regional_positions)
		if card.id in [&"druid_card_3", &"druid_card_5", &"necromancer_card_3", &"paladin_card_5"] and path != "divine-beam.png":
			for hero in heroes:
				if card.id != &"druid_card_3" or area.contains(hero.global_position):
					_add(spec, hero.global_position, hero, window, delay, 65.0 * ratio)


func _cast_damage_waves(card: FieldCard, area: FieldCardArea, effect: Dictionary, phase: float) -> void:
	var interval := float(effect.wave_interval_seconds)
	var extent := 100.0 * area.bounds.size.x / 480.0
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
				_add(spec, points[index], null, span, start, extent, 0.0, 0, PackedVector2Array(), interval)


func trap_marker(card: FieldCard, point: Vector2, duration: float) -> int:
	_next_marker += 1
	_add(card.vfx[0], point, null, duration, 0.0, 65.0, 0.0, _next_marker)
	return _next_marker


func trap_impact(card: FieldCard, point: Vector2) -> void:
	_add(card.vfx[1], point, null, 0.65, 0.0, 100.0)


func remove_marker(marker: int) -> void:
	for index in range(_clips.size() - 1, -1, -1):
		if _clips[index].marker == marker:
			_clips.remove_at(index)
			queue_redraw()
			return


func _add(spec: Dictionary, point: Vector2, follow: Node2D, duration: float, delay: float,
		extent: float, radial := 0.0, marker := 0, regional_positions := PackedVector2Array(),
		phase_duration := PhaseDuration) -> void:
	var path := String(spec.path).get_file()
	var grid: Vector3i = Sheets.get(path, Vector3i.ZERO)
	if grid == Vector3i.ZERO or duration <= 0.0:
		return
	if not _textures.has(path):
		_textures[path] = load(Folder + path) as Texture2D
	var texture := _textures[path]
	if texture == null:
		return
	var clip := Clip.new()
	clip.texture = texture
	clip.frame_size = Vector2(grid.x, grid.y)
	clip.columns = texture.get_width() / grid.x
	clip.frames = grid.z
	clip.point = point
	clip.regional_positions = regional_positions
	clip.follow = follow
	clip.tracks_actor = follow != null
	clip.angle = deg_to_rad(float(spec.get("rotation_degrees", 0.0))) + radial
	clip.size = clip.frame_size * (extent / maxf(clip.frame_size.x, clip.frame_size.y))
	clip.lifetime = duration
	clip.elapsed = -delay
	clip.phase_duration = phase_duration
	clip.ground = spec.get("anchor", "") == "ground"
	clip.falling = spec.get("motion", "") == "vertical_fall"
	clip.landing = path == "arrow-impact.png"
	clip.tint = spec.get("experimental_recolor", false)
	clip.marker = marker
	_clips.append(clip)
	queue_redraw()


func advance(delta: float) -> void:
	if _clips.is_empty():
		return
	for index in range(_clips.size() - 1, -1, -1):
		var clip := _clips[index]
		clip.elapsed += delta
		if clip.elapsed >= clip.lifetime or (clip.tracks_actor and
				(not is_instance_valid(clip.follow) or not clip.follow.is_visible_in_tree())):
			_clips.remove_at(index)
	queue_redraw()


func clear() -> void:
	_clips.clear()
	queue_redraw()


func _draw() -> void:
	for clip in _clips:
		if clip.elapsed < 0.0:
			continue
		var point := clip.follow.global_position if is_instance_valid(clip.follow) else clip.point
		if not clip.regional_positions.is_empty():
			var step := mini(floori(clip.elapsed / PhaseDuration), clip.regional_positions.size() - 1)
			point = clip.regional_positions[step]
		var phase := fposmod(clip.elapsed, clip.phase_duration) / clip.phase_duration
		if clip.falling:
			if phase > 0.72:
				continue
			point.y -= clip.size.length() * 0.75 * (1.0 - phase / 0.72)
		if clip.landing and phase < 0.72:
			continue
		if clip.ground:
			point.y -= (absf(sin(clip.angle)) * clip.size.x + absf(cos(clip.angle)) * clip.size.y) * 0.5
		var frame := floori(clip.elapsed * Fps) % clip.frames
		var frame_cell := Vector2(frame % clip.columns, floori(float(frame) / clip.columns))
		draw_set_transform(to_local(point), clip.angle)
		var destination := Rect2(-clip.size * 0.5, clip.size)
		var source := Rect2(frame_cell * clip.frame_size, clip.frame_size)
		# The material uses the vertex tint as a per-placement silver recolor flag.
		var color := Color(0.0, 1.0, 1.0) if clip.tint else Color.WHITE
		draw_texture_rect_region(clip.texture, destination, source, color)
	draw_set_transform(Vector2.ZERO)
