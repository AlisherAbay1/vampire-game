class_name RaiseDeadDelivery
extends AbilityDelivery
## Открывает обряд: несколько секунд павших можно поднимать на свою сторону.

@export var window := 5.0
## Сколько слуг служит одновременно, с уровнем становится больше.
@export var limit := 3
@export var levels_per_thrall := 5
@export var service := 40.0
@export var burst_radius := 5.0


func cast(context: CastContext) -> void:
	var strength := context.damage / context.ability.damage
	context.caster.necromancer.open_rite(
		window, limit + context.level / levels_per_thrall, service, strength
	)
	var at := context.position()
	Fx.runes(context.world(), at + Vector3.UP * 0.1, context.color(), context.accent(), 8.0, window)
	Fx.shockwave(context.world(), at, context.color(), burst_radius, context.accent())
	context.strike_area(at, burst_radius)


func active_time() -> float:
	return window


func absorb(other: AbilityDelivery) -> bool:
	if other is not RaiseDeadDelivery:
		return false
	limit += 1
	return true


func _grow(factor: float) -> void:
	service *= factor
	limit = ceili(limit * factor)
