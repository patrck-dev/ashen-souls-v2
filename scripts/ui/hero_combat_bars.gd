class_name HeroCombatBars
extends Node2D

const WIDTH := 30.0
const TRACK := Color("#25252a")
const FULL_HP := Color("#83d89c")
const LOW_HP := Color("#f0ca61")
const CRITICAL_HP := Color("#ea726f")
const RECHARGING := Color("#dfad43")
const READY := Color("#fff0aa")

var health_fraction := 1.0
var skill_fraction := 1.0
var _cooldown: float


func setup(config: HeroConfig, health: CombatHealth, cooldown: float) -> void:
	var profile := config.animation
	var idle_offset := profile.frame_offset(HeroAnimation.Pose.IDLE, 0, false)
	position.y = idle_offset.y - profile.main_frame_size() * 0.5
	z_index = 3
	_cooldown = cooldown
	_on_health_changed(health.current, health.maximum)
	health.changed.connect(_on_health_changed)


func set_remaining(remaining: float) -> void:
	if _cooldown <= 0.0:
		return
	var fraction := clampf(1.0 - remaining / _cooldown, 0.0, 1.0)
	if fraction != skill_fraction:
		skill_fraction = fraction
		queue_redraw()


func _on_health_changed(current: float, maximum: float) -> void:
	health_fraction = clampf(current / maximum, 0.0, 1.0) if maximum > 0.0 else 0.0
	visible = current > 0.0
	queue_redraw()


func _draw() -> void:
	var health_color := FULL_HP
	if health_fraction <= 0.25:
		health_color = CRITICAL_HP
	elif health_fraction <= 0.5:
		health_color = LOW_HP
	_bar(-9.0, 3.0, health_fraction, health_color)
	if _cooldown > 0.0:
		_bar(-5.0, 2.0, skill_fraction, READY if skill_fraction >= 1.0 else RECHARGING)


func _bar(y: float, height: float, fraction: float, color: Color) -> void:
	var point := Vector2(-WIDTH * 0.5, y)
	draw_rect(Rect2(point, Vector2(WIDTH, height)), TRACK)
	if fraction > 0.0:
		draw_rect(Rect2(point, Vector2(WIDTH * fraction, height)), color)
