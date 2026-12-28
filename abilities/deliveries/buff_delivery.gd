class_name BuffDelivery
extends AbilityDelivery
## Усиливает самого вампира. Урон способности получают те, кто рядом в момент вспышки.

## Пределы для слитых усилений: больше не даст никакое слияние.
const MAX_SPEED := 2.0
const MAX_DAMAGE := 4.0

@export var duration := 8.0
@export var speed := 1.4
@export var damage := 1.4
@export var burst_radius := 4.0
## Чем окружён вампир, пока действует сила.
@export var guardian := Guardian.Kind.NONE


func cast(context: CastContext) -> void:
	context.caster.buffs.apply(context.ability.id, duration, speed, damage)
	Blast.play(
		context.world(),
		context.position(),
		Matter.of(context.paint),
		context.color(),
		context.accent(),
		burst_radius * 0.6
	)
	Fx.shockwave(
		context.world(), context.position(), context.color(), burst_radius, context.accent()
	)
	Guardian.surround(context.caster, guardian, duration, context.color(), context.accent())
	context.strike_area(context.position(), burst_radius)
	context.caster.channels.open(self, context, duration)


func active_time() -> float:
	return duration


func absorb(other: AbilityDelivery, _own: AbilityData, _added: AbilityData) -> bool:
	if other is not BuffDelivery:
		return false
	speed = minf(speed + other.speed - 1.0, maxf(speed, MAX_SPEED))
	damage = minf(damage + other.damage - 1.0, maxf(damage, MAX_DAMAGE))
	guardian = maxi(guardian, other.guardian) as Guardian.Kind
	return true


func role() -> Role:
	return Role.BODY


func strikes() -> float:
	return duration * 0.7


func shortened() -> AbilityDelivery:
	return ProjectileDelivery.crescent()


func _grow(factor: float) -> void:
	duration *= factor
	burst_radius *= factor
