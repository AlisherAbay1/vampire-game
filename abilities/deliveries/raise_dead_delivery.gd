class_name RaiseDeadDelivery
extends AbilityDelivery
## Открывает обряд: несколько секунд павших можно поднимать на свою сторону.
## Чужая сила пропитывает поднятых и вырывается там, где они встают.

@export var window := 5.0
## Сколько слуг служит одновременно, с уровнем становится больше.
@export var limit := 3
@export var levels_per_thrall := 5
@export var service := 40.0
@export var burst_radius := 5.0


func cast(context: CastContext) -> void:
	var strength := context.damage / context.ability.damage
	context.caster.necromancer.open_rite(
		window, limit + context.level / levels_per_thrall, service, strength, essences
	)
	if not payload.is_empty():
		_await_risen(context)
	var at := context.position()
	Fx.runes(context.world(), at + Vector3.UP * 0.1, context.color(), context.accent(), 8.0, window)
	Fx.shockwave(context.world(), at, context.color(), burst_radius, context.accent())
	context.strike_area(at, burst_radius)


## Пока открыт обряд, каждый поднятый приносит с собой вложенную силу.
func _await_risen(context: CastContext) -> void:
	var turn := [0]
	var burst := func(thrall: Enemy) -> void:
		var part: AbilityDelivery = payload[turn[0] % payload.size()]
		turn[0] += 1
		part.cast(context.landed(part, thrall.global_position))
	var necromancer := context.caster.necromancer
	necromancer.risen.connect(burst)
	var closing := context.caster.create_tween()
	closing.tween_callback(necromancer.risen.disconnect.bind(burst)).set_delay(window)


func active_time() -> float:
	return window


func absorb(other: AbilityDelivery, _own: AbilityData, _added: AbilityData) -> bool:
	if other is not RaiseDeadDelivery:
		return false
	limit += 1
	return true


func role() -> Role:
	return Role.SERVANT


func strikes() -> float:
	return 3.0


func shortened() -> AbilityDelivery:
	return CorpseBlastDelivery.new()


func _grow(factor: float) -> void:
	service *= factor
	limit = ceili(limit * factor)
