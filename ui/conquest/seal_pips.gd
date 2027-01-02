class_name SealPips
extends Control
## Печати места в ряд: взятые истекают кровью, последней стоит корона владыки.

const GAP := 30.0
const RADIUS := 8.0
const CROWN_GAP := 40.0
const OUTLINE := Color(0.05, 0.0, 0.02, 0.9)
const EMPTY := Color(0.16, 0.12, 0.1, 0.85)

var _total := 0
var _taken := 0
var _is_throne_open := false
var _is_land_taken := false


func display(total: int, taken: int, is_throne_open: bool, is_land_taken: bool) -> void:
	_total = total
	_taken = taken
	_is_throne_open = is_throne_open
	_is_land_taken = is_land_taken
	queue_redraw()


func _draw() -> void:
	var middle := size.y * 0.5
	var crown := Vector2(size.x - 14.0, middle)
	_draw_crown(crown, _crown_color())
	for i in _total:
		var at := crown + Vector2.LEFT * (CROWN_GAP + GAP * (_total - 1 - i))
		_draw_gem(at, RADIUS + 3.0, OUTLINE)
		_draw_gem(at, RADIUS + 1.0, Seal.GOLD)
		_draw_gem(at, RADIUS - 1.0, Seal.BLOOD if i < _taken else EMPTY)


func _crown_color() -> Color:
	if _is_land_taken:
		return Seal.BLOOD
	return Seal.GOLD if _is_throne_open else Seal.GOLD.darkened(0.6)


func _draw_gem(at: Vector2, radius: float, color: Color) -> void:
	var points := PackedVector2Array()
	for way: Vector2 in [Vector2.UP, Vector2.RIGHT, Vector2.DOWN, Vector2.LEFT]:
		points.append(at + way * radius)
	draw_colored_polygon(points, color)


func _draw_crown(at: Vector2, color: Color) -> void:
	var shape: Array[Vector2] = [
		Vector2(-11, 8),
		Vector2(-13, -6),
		Vector2(-6, 0),
		Vector2(0, -10),
		Vector2(6, 0),
		Vector2(13, -6),
		Vector2(11, 8),
	]
	var points := PackedVector2Array(
		shape.map(func(corner: Vector2) -> Vector2: return at + corner)
	)
	draw_colored_polygon(points, color)
	points.append(points[0])
	draw_polyline(points, OUTLINE, 2.0, true)
