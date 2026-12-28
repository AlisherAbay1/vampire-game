class_name ScorchWork
extends Working
## Роспись: взгляд вампира чертит по земле раскалённую черту, и она взрывается
## вся, от первой точки до последней.

const DRAW_TIME := 1.7
const STEP := 0.9
const ERUPT_GAP := 0.05
const MOST := 60

var _points: PackedVector3Array = []
var _lines: Array[MeshInstance3D] = []
var _erupted := 0
var _pen: MeshInstance3D


func _begin() -> void:
	_pen = rod(1)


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
	var at := ground(context.aim_point(spec.reach)) + Vector3.UP * 0.08
	span(_pen, context.hand(), at, 0.07)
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
		span(line, _points[-1], next, 0.28)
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
		graze(enemy, 1.0, Vector3.UP * 5.0, 0.12)
	if index % 6 == 0:
		EventBus.impact.emit(at, 0.35)
