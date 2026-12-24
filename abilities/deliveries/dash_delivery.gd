class_name DashDelivery
extends AbilityDelivery
## Рывок с ударом по всем на пути.

@export var speed := 34.0
@export var time := 0.24
@export var width := 1.5
## Сколько рывков подряд.
@export var count := 1


func cast(context: CastContext) -> void:
	context.repeat(count, time + 0.1, _dash.bind(context))


func _dash(_index: int, context: CastContext) -> void:
	if context.is_caster_busy():
		return
	DashTrail.follow(context.caster, context.paint, width, time)
	context.caster.motor.dash(
		speed,
		time,
		width,
		func(enemy: Enemy, dir: Vector3) -> void: context.strike(enemy, 1.0, dir * 5.0)
	)


func absorb(other: AbilityDelivery) -> bool:
	if other is not DashDelivery:
		return false
	count += other.count
	power = maxf(power, other.power)
	speed = maxf(speed, other.speed)
	return true


func _grow(factor: float) -> void:
	width *= factor
	speed *= factor
