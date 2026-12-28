class_name DashDelivery
extends AbilityDelivery
## Рывок с ударом по всем на пути.

@export var speed := 34.0
@export var time := 0.24
@export var width := 1.5
## Сколько рывков подряд.
@export var count := 1


func cast(context: CastContext) -> void:
	var fuse := LandingFuse.new(self, context, count)
	context.repeat(count, time + 0.1, _dash.bind(context, fuse))


## Груз остаётся там, где рывок закончился.
func _dash(_index: int, context: CastContext, fuse: LandingFuse) -> void:
	if context.is_caster_busy():
		return
	if fuse.is_loaded():
		var stop := context.caster.create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
		stop.tween_interval(time + 0.02)
		stop.tween_callback(func() -> void: fuse.fire(context.position()))
	DashTrail.follow(context.caster, context.paint, width, time)
	context.caster.motor.dash(
		speed,
		time,
		width,
		func(enemy: Enemy, dir: Vector3) -> void: context.strike(enemy, 1.0, dir * 5.0)
	)


func absorb(other: AbilityDelivery, _own: AbilityData, _added: AbilityData) -> bool:
	if other is not DashDelivery:
		return false
	count += other.count
	power = maxf(power, other.power)
	speed = maxf(speed, other.speed)
	return true


func family() -> Family:
	return Family.STEP


func strikes() -> float:
	return float(count)


func shortened() -> AbilityDelivery:
	return ProjectileDelivery.crescent()


func _grow(factor: float) -> void:
	width *= factor
	speed *= factor
