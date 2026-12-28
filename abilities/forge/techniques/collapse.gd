class_name CollapseTechnique
extends Technique
## Обвал: столп вырастает до крыш и рушится вперёд, давя всех, кто под ним.

const MODEL := preload("res://assets/models/pillar.glb")
const LENGTH := 1.45
const GROW_TIME := 0.22
const FALL_TIME := 0.34
const AHEAD := 3.0
## Столп растёт в высоту быстрее, чем в толщину, и не заслоняет врагов.
const GIRTH := 0.6

var _from := Vector3.ZERO
var _way := Vector3.FORWARD
var _pillar: Node3D
var _has_fallen := false


func _begin() -> void:
	_way = context.forward()
	_from = ground(context.position() + _way * AHEAD)
	_pillar = take(MODEL)
	_pose(0.05, 0.0)
	Fx.runes(world(), _from + Vector3.UP * 0.1, color(), accent(), 1.6, 0.6)
	Fx.dust(world(), _from, 1.5, color())


func _work(_delta: float) -> void:
	var grown := ease(minf(age / GROW_TIME, 1.0), 0.4)
	var fall := clampf((age - GROW_TIME) / FALL_TIME, 0.0, 1.0)
	var sunk := smoothstep(spec.duration - 0.3, spec.duration, age)
	_pose(maxf(grown, 0.05), fall * fall * PI * 0.49, sunk)
	if fall >= 1.0 and not _has_fallen:
		_has_fallen = true
		_crash()


func _pose(grown: float, angle: float, sunk := 0.0) -> void:
	var size := spec.reach / LENGTH * grown
	var at := _from + Vector3.DOWN * sunk * 1.2
	topple(_pillar, at, _way, angle, size)
	_pillar.basis *= Basis.from_scale(Vector3(GIRTH, 1.0, GIRTH))
	# Упавший столп лежит на земле, а не наполовину в ней.
	_pillar.global_position += Vector3.UP * 0.05 * size * sin(angle)


func _crash() -> void:
	var steps := maxi(int(spec.reach / 2.5), 2)
	for i in steps:
		var at := ground(_from + _way * spec.reach * (i + 0.6) / steps)
		spark(at + Vector3.UP * 0.5, 1.9, i)
		Fx.dust(world(), at, 1.8, color_of(i))
		Puffs.chunks(world(), at, FxShapes.rock(color_of(i), 0.3), 6, 7.0, 0.9, 0.9)
	NovaFx.ground_mark(
		world(), _from + _way * spec.reach * 0.5, color(), spec.reach * 0.5, 1.6, 0.0
	)
	EventBus.impact.emit(_from + _way * spec.reach * 0.5, 1.2)
	for enemy in Targeting.all(get_tree()):
		var end := _from + _way * spec.reach
		var closest := Geometry3D.get_closest_point_to_segment(enemy.global_position, _from, end)
		if enemy.gap_to(closest) < spec.size:
			hit(enemy, 1.0, Vector3.UP * 7.0)


## Обломки разлетаются от него в стороны.
func _finish() -> void:
	var middle := _from + _way * spec.reach * 0.6
	burst(middle + Vector3.UP * 0.6, spec.size * 1.3)
	hit_area(middle, spec.reach * 0.45, 0.5, 9.0)
