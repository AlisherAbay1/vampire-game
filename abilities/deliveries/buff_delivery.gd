class_name BuffDelivery
extends AbilityDelivery
## Усиливает самого вампира. Урон способности получают те, кто рядом в момент вспышки.

@export var duration := 8.0
@export var speed := 1.4
@export var damage := 1.4
@export var burst_radius := 4.0
## Чем окружён вампир, пока действует сила.
@export var guardian := Guardian.Kind.NONE


func cast(context: CastContext) -> void:
	context.caster.buffs.apply(context.ability.id, duration, speed, damage)
	Fx.burst(context.world(), context.position() + Vector3.UP, context.color(), burst_radius)
	Guardian.surround(context.caster, guardian, duration, context.color(), context.accent())
	context.strike_area(context.position(), burst_radius)


func active_time() -> float:
	return duration


func absorb(other: AbilityDelivery) -> bool:
	if other is not BuffDelivery:
		return false
	speed *= other.speed
	damage *= other.damage
	guardian = maxi(guardian, other.guardian) as Guardian.Kind
	return true


func _grow(factor: float) -> void:
	duration *= factor
	burst_radius *= factor
