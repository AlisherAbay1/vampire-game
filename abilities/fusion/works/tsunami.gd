class_name TsunamiWork
extends Working
## Вал: стена стихии катится по улице, поднимает врагов и несёт их перед собой,
## а потом обрушивается вместе с ними.

const SPEED := 10.0
const HEIGHT := 3.8
const TICK := 0.12

var _way := Vector3.FORWARD
var _crest: Node3D
var _tick := 0.0
var _count := 0


func _begin() -> void:
	_way = context.forward()
	global_position = ground(context.position() + _way * 3.0)
	rotation.y = atan2(-_way.x, -_way.z)
	_crest = Node3D.new()
	add_child(_crest)
	# Любая стихия здесь течёт: лава, кровь и песок гуще воды и почти без пены.
	var is_clear := matter() in [Matter.Kind.WATER, Matter.Kind.ICE, Matter.Kind.LIGHTNING]
	var paint := FxMaterials.water(color(), accent(), 0.8 if is_clear else 0.1, 0.45)
	paint.set_shader_parameter(&"grain", Vector2(26.0, 2.4))
	paint.set_shader_parameter(&"taper", 1.0)
	var sweep := 1.5
	var reach := spec.size / sin(sweep * 0.5)
	for i in 2:
		var wall := Fx.part(_crest, FxShapes.arc(sweep, 0.9 - i * 0.05, HEIGHT / reach), paint)
		wall.scale = Vector3(reach, reach * (1.0 - i * 0.3), reach)
		wall.position.z = reach * 0.92 + i * 0.5
	lamp(self, 12.0)


func _work(delta: float) -> void:
	var next := global_position + _way * SPEED * delta
	if is_walled(global_position + Vector3.UP, next + Vector3.UP + _way):
		age = maxf(age, spec.duration)
		return
	global_position = ground(next)
	_crest.scale.y = minf(age * 4.0, 1.0) * minf((spec.duration - age) * 3.0 + 0.2, 1.0)
	var side := _way.cross(Vector3.UP)
	for enemy in Targeting.all(get_tree()):
		var to := enemy.global_position - global_position
		var ahead := to.dot(_way)
		if absf(to.dot(side)) > spec.size + enemy.data.radius or absf(ahead) > 1.6:
			continue
		# Волна несёт врага на гребне, пока не разобьётся.
		enemy.mover.push(_way * SPEED * 1.25)
		if graze(enemy, 0.8, _way * SPEED * 1.25 + Vector3.UP * 2.5, 0.45):
			spark(enemy.center(), 1.0, _count)
	_tick -= delta
	if _tick <= 0.0:
		_tick = TICK
		_count += 1
		var at := global_position + side * randf_range(-1.0, 1.0) * spec.size
		spark(at + Vector3.UP * randf_range(0.4, 1.8), 1.1, _count)


func _finish() -> void:
	var side := _way.cross(Vector3.UP)
	for i in 3:
		burst(global_position + side * (i - 1) * spec.size * 0.7 + Vector3.UP, spec.size * 0.6)
	EventBus.impact.emit(global_position, 0.7)
	hit_area(global_position, spec.size * 1.1, 2.5, 10.0)
