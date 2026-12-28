class_name WebWork
extends Working
## Сеть: узлы разлетаются вокруг прицела, между ними натягиваются нити.
## Нити режут и вяжут каждого, кто их коснулся, а в конце сеть стягивается в узел.

const THROW := 0.35
const HEIGHT := 1.1
const SNAP := 0.45

var _nodes: Array[Node3D] = []
var _threads: Array[MeshInstance3D] = []
var _slow := StatusEffect.new()


func _begin() -> void:
	_slow.kind = StatusEffect.Kind.SLOW
	_slow.duration = 0.8
	_slow.strength = 0.6
	global_position = ground(context.landing_point(spec.reach))
	for i in spec.amount:
		var node := Node3D.new()
		node.top_level = true
		add_child(node)
		node.add_child(token(0.3, i))
		node.global_position = context.hand()
		_nodes.append(node)
	for i in spec.amount * 2:
		_threads.append(rod(i))
	lamp(self, 12.0)


func _work(_delta: float) -> void:
	var thrown := minf(age / THROW, 1.0)
	var spread := spec.size * minf((spec.duration - age) / SNAP, 1.0)
	for i in _nodes.size():
		var out := Vector3.FORWARD.rotated(Vector3.UP, TAU * i / _nodes.size() + age * 0.25)
		var place := global_position + out * spread + Vector3.UP * HEIGHT
		_nodes[i].global_position = context.hand().lerp(place, thrown) if thrown < 1.0 else place
	var center := global_position + Vector3.UP * HEIGHT
	for i in _nodes.size():
		var here := _nodes[i].global_position
		span(_threads[i * 2], here, _nodes[(i + 1) % _nodes.size()].global_position, 0.06)
		span(_threads[i * 2 + 1], here, center, 0.04)
		if thrown >= 1.0:
			_cut(here, _nodes[(i + 1) % _nodes.size()].global_position)
			_cut(here, center)
	if spec.duration - age < SNAP:
		pull(global_position, spec.size * 1.2, 16.0)


func _cut(from: Vector3, to: Vector3) -> void:
	for enemy in Targeting.all(get_tree()):
		var closest := Geometry3D.get_closest_point_to_segment(enemy.center(), from, to)
		if enemy.gap_to(closest) > 0.25 or not graze(enemy, 0.7, Vector3.ZERO, 0.5):
			continue
		enemy.status.apply(_slow, 0.0)
		spark(closest, 0.7, int(age * 3.0))


func _finish() -> void:
	burst(global_position + Vector3.UP, spec.size * 0.7)
	EventBus.impact.emit(global_position, 0.5)
	hit_area(global_position, spec.size * 0.8, 2.0, 4.0)
