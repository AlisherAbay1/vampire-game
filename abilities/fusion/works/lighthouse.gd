class_name LighthouseWork
extends Working
## Маяк: столб света встаёт там, куда смотрел вампир, и метёт улицу лучами по кругу.

const HEIGHT := 1.2
const SPIN := 1.7
const WIDTH := 0.32

var _beams: Array[MeshInstance3D] = []
var _core: Node3D


func _begin() -> void:
	global_position = ground(context.landing_point(spec.reach))
	_core = orb(0.6)
	_core.position.y = HEIGHT
	add_child(_core)
	var pole := rod(1)
	span(pole, global_position, global_position + Vector3.UP * 7.0, 0.22)
	for i in spec.amount:
		_beams.append(rod(i))
	Fx.runes(world(), global_position + Vector3.UP * 0.1, color(), accent(), 2.5, spec.duration)
	lamp(_core, 16.0)


func _work(_delta: float) -> void:
	var from := global_position + Vector3.UP * HEIGHT
	var grown := minf(age * 2.5, 1.0) * minf((spec.duration - age) * 4.0, 1.0)
	for i in _beams.size():
		# Лучи разгоняются: чем дольше горит маяк, тем быстрее он метёт.
		var angle := TAU * i / _beams.size() + age * SPIN + age * age * 0.12
		var out := Vector3(cos(angle), 0, sin(angle))
		var to := from + out * spec.size * grown
		var query := PhysicsRayQueryParameters3D.create(from, to, Layers.WORLD)
		var wall := get_world_3d().direct_space_state.intersect_ray(query)
		if not wall.is_empty():
			to = wall.position
		span(_beams[i], from, to, WIDTH * grown)
		for enemy in Targeting.all(get_tree()):
			var closest := Geometry3D.get_closest_point_to_segment(enemy.center(), from, to)
			if enemy.gap_to(closest) <= WIDTH + 0.2 and graze(enemy, 1.0, out * 4.0, 0.4):
				spark(closest, 1.0, i)


func _finish() -> void:
	burst(global_position + Vector3.UP * HEIGHT, 3.0)
