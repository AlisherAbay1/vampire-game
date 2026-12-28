class_name ScorchWork
extends Working
## Роспись: взгляд вампира чертит по земле раскалённую черту, и она взрывается
## вся, от первой точки до последней. Перо само выписывает петли вокруг взгляда,
## поэтому узор ложится, даже если вампир смотрит в одну точку.

const DRAW_TIME := 1.7
const STEP := 0.9
const ERUPT_GAP := 0.05
const ERUPT_REST := 0.25
const MOST := 60
## Размах петель и сколько их в секунду. Вглубь перо ходит чаще, чем вбок: выходит узел.
const SWAY := 2.8
const LOOPS := 0.9
const DEPTH := 1.5

var _points: PackedVector3Array = []
var _lines: Array[MeshInstance3D] = []
var _erupted := 0
var _pen: MeshInstance3D


func _begin() -> void:
	_pen = rod(1, 2.0)


func _work(_delta: float) -> void:
	if age < DRAW_TIME:
		_draw()
		return
	_pen.visible = false
	var due := mini(int((age - DRAW_TIME - 0.15) / ERUPT_GAP), _points.size())
	while _erupted < due:
		_erupt(_erupted)
		_erupted += 1
	if _erupted >= _points.size():
		queue_free()


func _draw() -> void:
	var turn := age * LOOPS * TAU
	var loop := (
		context.forward().cross(Vector3.UP) * sin(turn) + context.forward() * sin(turn * DEPTH)
	)
	var at := ground(context.landing_point(spec.reach) + loop * SWAY) + Vector3.UP * 0.08
	span(_pen, context.hand(), at, 0.1)
	if _points.is_empty():
		_points.append(at)
		return
	var last := _points[-1]
	# Быстрый взгляд не рвёт черту: пропущенные точки встают между.
	var steps := mini(int(last.distance_to(at) / STEP), 12)
	for i in steps:
		if _points.size() >= MOST:
			return
		var next := ground(last.move_toward(at, STEP * (i + 1))) + Vector3.UP * 0.08
		var line := rod(_points.size(), 2.0)
		span(line, _points[-1], next, 0.36)
		if _points.size() % 3 == 0:
			NovaFx.ground_mark(world(), next, color(), 1.2, DRAW_TIME + 1.0, 0.0)
		_lines.append(line)
		_points.append(next)
	for enemy in foes(at, 0.8):
		graze(enemy, 0.3)


func _erupt(index: int) -> void:
	var at := _points[index]
	if index > 0:
		_lines[index - 1].queue_free()
	Fx.pillar(world(), at, color_of(index), color_of(index + 1), 0.8, 7.0)
	if index % 2 == 0:
		spark(at + Vector3.UP * 0.8, spec.size * 0.7, index / 2)
	for enemy in foes(at, spec.size):
		graze(enemy, 1.0, Vector3.UP * 5.0, ERUPT_REST)
	if index % 6 == 0:
		EventBus.impact.emit(at, 0.35)
