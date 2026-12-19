class_name HeroCombatVfx
extends AnimatedSprite2D
## Réplica visual sem estado de combate. Sequências de atlas são compartilhadas.

static var _frames: Dictionary[HeroActionEffect, SpriteFrames] = {}

var _spin: float


static func spawn(spec: HeroActionEffect, parent: Node2D, point: Vector2, direction: Vector2,
		action_duration: float) -> HeroCombatVfx:
	if not spec.valid_sheet():
		return null
	if not _frames.has(spec):
		var frames := SpriteFrames.new()
		frames.set_animation_loop(&"default", false)
		frames.set_animation_speed(&"default", spec.fps)
		for index in spec.frame_count:
			var atlas_frame := AtlasTexture.new()
			atlas_frame.atlas = spec.texture
			atlas_frame.region = spec.frame_rect(index)
			atlas_frame.filter_clip = true
			frames.add_frame(&"default", atlas_frame)
		_frames[spec] = frames
	var effect := HeroCombatVfx.new()
	effect.sprite_frames = _frames[spec]
	effect.scale = spec.scale
	if spec.ground_projection:
		effect.scale *= GroundArea.settings.axis_scale
	effect.rotation = deg_to_rad(spec.rotation_degrees) + (direction.angle() if spec.aim else 0.0)
	effect.flip_h = spec.mirror and direction.x < 0.0
	effect.z_index = spec.z_index
	effect._spin = deg_to_rad(spec.spin_degrees_per_second)
	var effect_offset := spec.offset.rotated(direction.angle()) if spec.aim else spec.offset
	parent.add_child(effect)
	effect.global_position = point + effect_offset + spec.world_offset
	var duration := action_duration if spec.use_action_duration else spec.lifetime
	var cycle := spec.cycle_duration()
	var count := ceili(duration / (cycle + spec.repeat_gap)) if duration > 0.0 else spec.repetitions
	var timeline := effect.create_tween()
	for index in maxi(1, count):
		timeline.tween_callback(effect._restart)
		var played := cycle
		if duration > 0.0:
			played = minf(cycle, duration - index * (cycle + spec.repeat_gap))
		timeline.tween_interval(maxf(0.0, played))
		if index + 1 < count and spec.repeat_gap > 0.0:
			timeline.tween_callback(effect.hide)
			timeline.tween_interval(spec.repeat_gap)
	timeline.tween_callback(effect.queue_free)
	return effect


func _ready() -> void:
	set_process(not is_zero_approx(_spin))


func _process(delta: float) -> void:
	rotation += _spin * delta


func _restart() -> void:
	show()
	stop()
	play()
