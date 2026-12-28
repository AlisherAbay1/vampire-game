class_name DecoyWork
extends Working
## Приманка: вампир отскакивает, а на его месте остаётся двойник.
## Враги бросаются на двойника, и он взрывается вместе с ними.

const FORM := preload("res://actors/enemies/servants/double.tres")
const LEAP_TIME := 0.22
const LEAP_SPEED := 40.0
const PULSE := 0.8

var _double: Enemy
var _pulse := PULSE


func _begin() -> void:
	var at := context.position()
	global_position = at
	# Двойник не бьёт: его дело стоять и злить.
	var strength := context.damage / context.ability.damage
	_double = context.caster.necromancer.serve(FORM, at, spec.duration + 1.0, strength)
	_double.allegiance.is_lure = true
	_double.health.maximum *= 4.0
	_double.health.current = _double.health.maximum
	Fx.runes(world(), at + Vector3.UP * 0.1, color(), accent(), spec.size, spec.duration)
	if not context.is_remote() and not context.is_caster_busy():
		var way := context.caster.motor.dash_direction()
		if context.caster.move_input().length() < 0.1:
			way = -context.forward()
		context.caster.motor.dash(LEAP_SPEED, LEAP_TIME, 1.2, _brush, way)


func _brush(enemy: Enemy, dir: Vector3) -> void:
	hit(enemy, 0.5, dir * 2.0)


func _work(delta: float) -> void:
	if not is_instance_valid(_double) or not _double.is_alive():
		_finish()
		queue_free()
		return
	global_position = _double.global_position
	_pulse -= delta
	if _pulse > 0.0:
		return
	_pulse = PULSE
	Fx.shockwave(world(), global_position, color(), spec.size, accent())
	for enemy in foes(global_position, spec.size * 1.8):
		var to := global_position - enemy.global_position
		to.y = 0.0
		hit(enemy, 0.4, to.limit_length(1.0) * 8.0)


func _finish() -> void:
	if is_instance_valid(_double):
		_double.queue_free()
	burst(global_position + Vector3.UP, spec.size * 1.2)
	Fx.shockwave(world(), global_position, accent(), spec.size * 1.3, color())
	EventBus.impact.emit(global_position, 0.8)
	hit_area(global_position, spec.size * 1.2, 3.0, 14.0)
