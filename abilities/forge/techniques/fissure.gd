class_name FissureTechnique
extends Technique
## Раскол: колун вырастает, рубит землю, и по ней бежит трещина. Когда она добегает до конца,
## из неё разом вырывается всё, что было внутри.

const MODEL := preload("res://assets/models/cleaver.glb")
const LENGTH := 1.15
const CHOP_TIME := 0.16
const CRACK_SPEED := 42.0
const STEP := 1.5
const SWAY := 0.55
const RAISED := -0.5

var _from := Vector3.ZERO
var _way := Vector3.FORWARD
var _blade: Node3D
var _points: PackedVector3Array = []
var _seams: Array[MeshInstance3D] = []


func _begin() -> void:
	_way = context.forward()
	_from = ground(context.position() + _way * 1.5)
	_points.append(_from + _way * STEP)
	_blade = take(MODEL)
	topple(_blade, _from, _way, RAISED, spec.size)


func _work(_delta: float) -> void:
	var chop := minf(age / CHOP_TIME, 1.0)
	topple(_blade, _from, _way, lerpf(RAISED, PI * 0.47, chop * chop), spec.size)
	if chop < 1.0:
		return
	if _seams.is_empty():
		_strike_ground()
	var wanted := mini(int((age - CHOP_TIME) * CRACK_SPEED / STEP), spec.amount)
	while _seams.size() < wanted:
		_tear()
	# Клинок уходит в землю, щель мерцает.
	_blade.scale = Vector3.ONE * spec.size * (1.0 - smoothstep(0.3, 0.5, age))
	for i in _seams.size():
		span(_seams[i], _points[i], _points[i + 1], 0.1 + 0.05 * sin(age * 30.0 + i))


func _strike_ground() -> void:
	_tear()
	burst(_points[0] + Vector3.UP * 0.3, 1.2)
	Fx.dust(world(), _points[0], 2.0, color())
	EventBus.impact.emit(_points[0], 0.6)


## Щель идёт зигзагом и поднимает по краям камни.
func _tear() -> void:
	var index := _points.size()
	var side := _way.cross(Vector3.UP) * SWAY * (1.0 if index % 2 else -1.0)
	var next := ground(_from + _way * STEP * (index + 1) + side)
	_points.append(next + Vector3.UP * 0.08)
	_seams.append(rod(index, 1.8))
	NovaFx.ground_mark(world(), next, color_of(index), 1.5, spec.duration + 0.6, 0.0)
	Puffs.chunks(world(), next, FxShapes.rock(color_of(index), 0.24), 5, 6.0, 0.6, 0.8)
	hit_area(next, 1.7, 0.6, 3.0)


func _finish() -> void:
	for i in _points.size():
		var at := _points[i]
		spark(at + Vector3.UP * 0.6, 1.3, i)
		if i % 2 == 0:
			Fx.pillar(world(), at, color_of(i), color_of(i + 1), 0.35, 5.0)
			SpellFx.spikes(world(), at, color_of(i).darkened(0.4), 1.2)
	EventBus.impact.emit(_points[-1], 0.8)
	for enemy in Targeting.all(get_tree()):
		for i in _points.size():
			if enemy.gap_to(_points[i]) < 1.7:
				hit(enemy, 1.4, Vector3.UP * 9.0)
				break
