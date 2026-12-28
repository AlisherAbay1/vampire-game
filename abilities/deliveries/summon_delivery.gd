class_name SummonDelivery
extends AbilityDelivery
## Призывает теней или двойников, которые сами ищут врагов.

## Больше теней разом не бывает, сколько бы сил ни слили: новые сменяют старых.
const MAX_MINIONS := 8

@export var count := 3
## Сколько ударов нанесёт каждая тень и какую долю урона способности несёт удар.
@export var blows := 8
@export var blow_share := 0.5
@export var duration := 12.0
@export var form: EnemyData
## Призрачная тень или двойник из плоти.
@export var ghostly := true


func cast(context: CastContext) -> void:
	var amount := mini(count, MAX_MINIONS)
	_dismiss_extra(context, amount)
	for i in amount:
		# Полукругом впереди, но не перед самым прицелом.
		var side := 1.0 if i % 2 == 0 else -1.0
		var turn := side * (0.6 + 0.35 * floorf(i * 0.5))
		var dir := context.forward().rotated(Vector3.UP, turn)
		var minion := ShadowMinion.new()
		minion.form = form
		minion.ghostly = ghostly
		minion.color = context.color()
		minion.essences = essences
		minion.lifetime = duration
		minion.blows = blows
		minion.master = context.caster
		minion.strike = func(enemy: Enemy) -> void: context.strike(enemy, blow_share)
		if not payload.is_empty():
			var part := payload[i % payload.size()]
			minion.farewell = func(at: Vector3) -> void: part.cast(context.landed(part, at))
		minion.position = context.position() + dir * 4.5
		context.world().add_child(minion)


func landings() -> int:
	return 1


## Второй призыв теней прибавляет их к первым.
func absorb(other: AbilityDelivery, _own: AbilityData, _added: AbilityData) -> bool:
	if other is not SummonDelivery:
		return false
	count = mini(count + other.count, MAX_MINIONS)
	blows = maxi(blows, other.blows)
	duration = maxf(duration, other.duration)
	return true


## Освобождает место: самые старые тени уходят первыми.
func _dismiss_extra(context: CastContext, coming: int) -> void:
	var present := context.tree().get_nodes_in_group(ShadowMinion.GROUP)
	for i in present.size() + coming - MAX_MINIONS:
		(present[i] as ShadowMinion).vanish()


func role() -> Role:
	return Role.SERVANT


func strikes() -> float:
	return count * blows * blow_share * 0.6


func shortened() -> AbilityDelivery:
	var copy: SummonDelivery = super()
	copy.count = 1
	copy.blows = 3
	copy.duration = 5.0
	return copy


func _grow(factor: float) -> void:
	count = mini(ceili(count * factor), MAX_MINIONS)
	duration *= factor
