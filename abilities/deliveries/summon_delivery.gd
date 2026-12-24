class_name SummonDelivery
extends AbilityDelivery
## Призывает теней или двойников, которые сами ищут врагов.

@export var count := 3
@export var duration := 12.0
@export var form: EnemyData
## Призрачная тень или двойник из плоти.
@export var ghostly := true


func cast(context: CastContext) -> void:
	for i in count:
		# Полукругом впереди, но не перед самым прицелом.
		var side := 1.0 if i % 2 == 0 else -1.0
		var turn := side * (0.6 + 0.35 * floorf(i * 0.5))
		var dir := context.forward().rotated(Vector3.UP, turn)
		var minion := ShadowMinion.new()
		minion.form = form
		minion.ghostly = ghostly
		minion.color = context.color()
		minion.lifetime = duration
		minion.strike = func(enemy: Enemy) -> void: context.strike(enemy)
		minion.position = context.position() + dir * 4.5
		context.world().add_child(minion)


func _grow(factor: float) -> void:
	count = ceili(count * factor)
	duration *= factor
