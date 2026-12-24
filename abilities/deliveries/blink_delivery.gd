class_name BlinkDelivery
extends AbilityDelivery
## Мгновенный перенос за спину врага под прицелом, затем к следующему. Без цели просто вперёд.

@export var reach := 32.0
## Сколько врагов подряд навестит вампир.
@export var jumps := 3
@export var interval := 0.16
@export var jump_reach := 12.0
@export var strike_radius := 2.6


func cast(context: CastContext) -> void:
	var head := context.caster.head
	var target := Targeting.along_ray(
		context.caster.get_world_3d(), context.tree(), head.eyes(), head.direction(), reach
	)
	if target == null:
		var way := context.aim_point(reach * 0.5) - context.position()
		_move(context, context.position() + way.limit_length(maxf(way.length() - 1.0, 0.0)))
		context.strike_area(context.position(), strike_radius)
		return
	var visited: Array[int] = []
	_visit(target, visited, context)
	context.repeat(jumps, interval, _jump.bind(visited, context))


func _jump(index: int, visited: Array[int], context: CastContext) -> void:
	# repeat начинает сразу, а первого врага вампир уже навестил.
	if index == 0:
		return
	var fresh := Targeting.in_radius(context.tree(), context.position(), jump_reach).filter(
		func(enemy: Enemy) -> bool: return enemy.get_instance_id() not in visited
	)
	if not fresh.is_empty():
		_visit(fresh.pick_random(), visited, context)


func _visit(enemy: Enemy, visited: Array[int], context: CastContext) -> void:
	visited.append(enemy.get_instance_id())
	var dir := enemy.global_position - context.position()
	dir.y = 0.0
	dir = dir.normalized()
	var behind := dir * (enemy.data.radius + 1.6)
	# За спиной может оказаться стена, тогда вампир появляется перед врагом.
	if not Targeting.is_clear(
		context.caster.get_world_3d(), enemy.center(), enemy.center() + behind * 1.3
	):
		behind = -behind
	_move(context, enemy.global_position + behind)
	var look := enemy.global_position - context.position()
	context.caster.rotation.y = atan2(-look.x, -look.z)
	SpellFx.slashes(context.world(), enemy.center(), context.color(), 2.2, 6)
	context.strike(enemy)


func _move(context: CastContext, to: Vector3) -> void:
	var from := context.position()
	SpellFx.bolt(context.world(), from + Vector3.UP, to + Vector3.UP, context.color(), 0.08, 0.3)
	Fx.burst(context.world(), from + Vector3.UP, context.accent(), 1.2)
	context.caster.global_position = to + Vector3.UP * 0.1
	context.caster.velocity = Vector3.ZERO


func absorb(other: AbilityDelivery) -> bool:
	if other is not BlinkDelivery:
		return false
	jumps += other.jumps
	return true


func _grow(factor: float) -> void:
	reach *= factor
	jumps = ceili(jumps * factor)
