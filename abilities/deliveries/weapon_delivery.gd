class_name WeaponDelivery
extends AbilityDelivery
## Даёт оружие вместо когтей на время. Урон оружия равен урону способности.

@export var weapon: WeaponData
@export var duration := 10.0


func cast(context: CastContext) -> void:
	context.caster.melee.equip(weapon, duration, context)
	Fx.burst(
		context.world(), context.position() + context.forward() + Vector3.UP, context.color(), 1.2
	)


func active_time() -> float:
	return duration


func absorb(other: AbilityDelivery) -> bool:
	if other is not WeaponDelivery:
		return false
	power += other.power
	duration = maxf(duration, other.duration)
	weapon.reach = maxf(weapon.reach, other.weapon.reach)
	return true


func _grow(factor: float) -> void:
	weapon = weapon.duplicate()
	weapon.reach *= factor
	duration *= factor
