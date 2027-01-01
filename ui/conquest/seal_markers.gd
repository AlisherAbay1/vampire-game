class_name SealMarkers
extends Control
## Метки поверх боя: где печати, престол и то, что нужно испытанию. За краем экрана метка
## прижимается к нему и показывает, куда повернуться.

## Цель видно лучше остальных, а срочное рассказывает о себе даже из-за края экрана.
enum Weight { USUAL, GOAL, URGENT }

const SIZE := 8.0
## Ближе к прицелу, чем на столько точек, печать рассказывает о себе. Говорит только одна,
## та, на которую смотрят.
const ATTENTION := 130.0
## Во столько точек от прицела обходится каждый метр до печати.
const FARNESS := 0.6
## Метка висит на такой высоте над местом.
const LIFT := 5.0
const BURNING := Color(1.0, 0.45, 0.15)
const SAFE := Color(0.7, 0.6, 1.0)
const OUTLINE := Color(0.05, 0.0, 0.02, 0.9)
## Поля, где метки не закрывают остальной интерфейс: слева, сверху, справа, снизу.
const MARGINS := Vector4(60.0, 210.0, 60.0, 250.0)

var _conquest: Conquest
var _player: Player


func bind(conquest: Conquest, player: Player) -> void:
	_conquest = conquest
	_player = player


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	if _conquest == null or _player.is_dead() or not _conquest.active:
		return
	if _conquest.trial:
		for mark in _conquest.trial.marks():
			_draw_mark(
				mark.global_position + Vector3.UP * _lift_of(mark), Seal.GOLD, [], Weight.GOAL
			)
	elif _conquest.phase == Conquest.Phase.THRONE:
		_draw_mark(_over(_conquest.throne), Seal.GOLD, ["Престол владыки"], Weight.GOAL)
	elif _conquest.phase == Conquest.Phase.FINALE:
		_draw_sun()
	elif _conquest.phase == Conquest.Phase.SEALS:
		var watched := _watched_district()
		for district in _conquest.districts:
			if not district.is_taken:
				_draw_district(district, district == watched)


## Печать, на которую смотрит вампир, или null. Из двух в одной стороне заметнее та, что рядом.
func _watched_district() -> District:
	var camera := get_viewport().get_camera_3d()
	var best: District = null
	var least := INF
	for district in _conquest.districts:
		var place := _over(district.seal)
		if district.is_taken or camera.is_position_behind(place):
			continue
		var gap := camera.unproject_position(place).distance_to(size * 0.5)
		var score := gap + place.distance_to(_player.global_position) * FARNESS
		if gap < ATTENTION and score < least:
			least = score
			best = district
	return best


func _draw_district(district: District, is_watched: bool) -> void:
	if not is_watched:
		_draw_mark(_over(district.seal), Seal.COLORS[district.seal.mood])
		return
	var data := district.data
	var story: Array[String] = [
		"%s: %s" % [data.title, data.trial_title()],
		"Дар: %s" % data.boon.summary,
	]
	_draw_mark(_over(district.seal), Seal.COLORS[district.seal.mood], story)


## Где всходит солнце владыки и видит ли оно вампира: от этого зависит, за чем прятаться.
func _draw_sun() -> void:
	var sun := Sunrise.current(get_tree())
	if sun and sun.is_on_victim:
		_draw_mark(sun.global_position, BURNING, ["Ты на свету!"], Weight.URGENT)
	elif sun:
		_draw_mark(sun.global_position, SAFE, ["Ты в тени"], Weight.URGENT)


static func _over(seal: Seal) -> Vector3:
	return seal.global_position + Vector3.UP * LIFT


## Над живым метка висит выше головы, над огнём и кругом прямо на нём.
static func _lift_of(mark: Node3D) -> float:
	return (mark as Enemy).data.height + 0.8 if mark is Enemy else 1.0


func _draw_mark(
	place: Vector3, color: Color, story: Array[String] = [], weight := Weight.USUAL
) -> void:
	var camera := get_viewport().get_camera_3d()
	var frame := Rect2(
		Vector2(MARGINS.x, MARGINS.y), size - Vector2(MARGINS.x + MARGINS.z, MARGINS.y + MARGINS.w)
	)
	var is_behind := camera.is_position_behind(place)
	var at := _behind(camera, place, frame) if is_behind else camera.unproject_position(place)
	var is_seen := not is_behind and frame.has_point(at)
	at = at.clamp(frame.position, frame.end)
	_draw_gem(at, SIZE * (1.0 if weight == Weight.USUAL else 1.5), color)
	var away := roundi(place.distance_to(_player.global_position))
	_write(at + Vector2(0, 30), "%d м" % away, color, 15)
	var letters := 22 if weight == Weight.URGENT else 16
	if is_seen or weight == Weight.URGENT:
		for i in story.size():
			_write(at + Vector2(0, 52 + 19 * i), story[i], color.lightened(0.35), letters)


## Тому, что за спиной, место на нижнем краю: слева или справа, смотря куда ближе повернуться.
func _behind(camera: Camera3D, place: Vector3, frame: Rect2) -> Vector2:
	var local := camera.global_transform.affine_inverse() * place
	return Vector2(size.x * (0.5 + local.x / maxf(local.z, 0.1)), frame.end.y)


func _draw_gem(at: Vector2, radius: float, color: Color) -> void:
	for layer: Array in [[radius + 2.5, OUTLINE], [radius, color]]:
		var points := PackedVector2Array()
		for way: Vector2 in [Vector2.UP, Vector2.RIGHT, Vector2.DOWN, Vector2.LEFT]:
			points.append(at + way * float(layer[0]))
		draw_colored_polygon(points, layer[1])


## Строка по середине. У края экрана сдвигается внутрь, чтобы не обрезаться.
func _write(at: Vector2, text: String, color: Color, font_size: int) -> void:
	var font := get_theme_default_font()
	var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	var left := clampf(at.x - width * 0.5, 8.0, size.x - width - 8.0)
	var corner := Vector2(left, at.y)
	draw_string_outline(font, corner, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, 5, OUTLINE)
	draw_string(font, corner, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)
