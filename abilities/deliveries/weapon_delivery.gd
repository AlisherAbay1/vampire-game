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
