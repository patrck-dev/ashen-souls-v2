class_name HeroAnimation
extends Resource

enum Pose { IDLE, RUN, BASIC, SKILL, HIT, FAINT }

@export var sheet: Texture2D
@export var attack_sheet: Texture2D
@export_range(1, 4) var basic_frame := 1
@export_range(1, 4) var skill_apply_frame := 1
@export_range(1.0, 60.0) var idle_fps := 4.0
@export_range(1.0, 60.0) var run_fps := 8.0
@export_range(1.0, 60.0) var skill_fps := 8.0
@export_range(0.01, 2.0) var basic_duration := 0.15
@export_range(1, 2) var death_frames := 1
@export_range(1.0, 60.0) var death_fps := 10.0
@export_range(0.0, 2.0) var faint_hold := 0.10
## Origem da estocada visual em relação aos pés, com o herói voltado para a direita.
@export var thrust_origin := Vector2(0, -26)
@export var skill_effect_height := 0.0
## Ordem no atlas principal: quatro idle, quatro run, hit e faint.
@export var main_pivots: PackedVector2Array
@export var attack_pivots: PackedVector2Array
## Pivô da última célula, quando o atlas possui uma pose de carregamento.
@export var carry_pivot := Vector2(-1, -1)

var _main_frames: Array[AtlasTexture] = []
var _attack_frames: Array[AtlasTexture] = []
var _carry_frame: AtlasTexture


func skill_apply_delay() -> float:
	return (skill_apply_frame - 1) / skill_fps


func prepare() -> void:
	if not _main_frames.is_empty():
		return
	var main_cell := main_frame_size()
	var attack_cell := attack_sheet.get_width() * 0.5
	for index: int in range(9 + death_frames):
		_main_frames.append(_slice(sheet, Rect2(index % 4 * main_cell, (index >> 2) * main_cell, main_cell, main_cell)))
	for index: int in range(4):
		_attack_frames.append(_slice(attack_sheet, Rect2(index % 2 * attack_cell, (index >> 1) * attack_cell,
			attack_cell, attack_cell)))


func main_frame_size() -> float:
	return sheet.get_width() * 0.25


func carry_texture() -> AtlasTexture:
	if carry_pivot.x < 0.0 or sheet == null:
		return null
	if _carry_frame == null:
		var cell := main_frame_size()
		var sheet_size := sheet.get_size()
		_carry_frame = _slice(sheet, Rect2(sheet_size - Vector2.ONE * cell, Vector2.ONE * cell))
	return _carry_frame


func carry_offset(flipped: bool) -> Vector2:
	var offset := Vector2.ONE * main_frame_size() * 0.5 - carry_pivot
	return Vector2(-offset.x if flipped else offset.x, offset.y)


func frame_texture(pose: Pose, frame: int) -> AtlasTexture:
	match pose:
		Pose.BASIC:
			return _attack_frames[basic_frame - 1]
		Pose.SKILL:
			return _attack_frames[frame]
	return _main_frames[_main_index(pose, frame)]


func frame_offset(pose: Pose, frame: int, flipped: bool) -> Vector2:
	var texture := frame_texture(pose, frame)
	var center := texture.get_size() * 0.5
	var pivot := Vector2(center.x, texture.get_height() - 2.0)
	if pose == Pose.BASIC or pose == Pose.SKILL:
		pivot.y = 94.0
		var index := basic_frame - 1 if pose == Pose.BASIC else frame
		if index < attack_pivots.size():
			pivot = attack_pivots[index]
	else:
		var index := _main_index(pose, frame)
		if index < main_pivots.size():
			pivot = main_pivots[index]
	var offset := center - pivot
	return Vector2(-offset.x if flipped else offset.x, offset.y)


func _main_index(pose: Pose, frame: int) -> int:
	match pose:
		Pose.RUN:
			return 4 + frame
		Pose.HIT:
			return 8
		Pose.FAINT:
			return 9 + frame
	return frame


func _slice(atlas: Texture2D, region: Rect2) -> AtlasTexture:
	var texture := AtlasTexture.new()
	texture.atlas = atlas
	texture.region = region
	texture.filter_clip = true
	return texture
