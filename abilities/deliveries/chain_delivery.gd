class_name ChainDelivery
extends AbilityDelivery
## Разряд бьёт врага у прицела и перескакивает на соседей.

@export var reach := 28.0
@export var jump_reach := 9.0
@export var jumps := 4
## Через сколько уровней добавляется ещё один прыжок.
@export var levels_per_jump := 4


func cast(context: CastContext) -> void:
	var from := context.hand()
	var current := _first(context)
	if current == null:
		Lightning.strike(context.world(), from, context.aim_point(reach), context.color())
		return
	var struck: Array[Enemy] = []
	var limit := jumps + context.level / levels_per_jump
	while current != null and struck.size() < limit:
		struck.append(current)
		Lightning.strike(context.world(), from, current.center(), context.color())
		from = current.center()
		context.strike(current)
		current = Targeting.nearest(context.tree(), from, jump_reach, struck)


func _first(context: CastContext) -> Enemy:
	if context.is_remote():
		return Targeting.nearest(context.tree(), context.position(), jump_reach)
	return Targeting.along_ray(
		context.space(), context.tree(), context.eyes(), context.look_direction(), reach
	)


func family() -> Family:
	return Family.RAY


func strikes() -> float:
	return jumps * 0.6


func _grow(factor: float) -> void:
	reach *= factor
	jump_reach *= factor
	jumps = ceili(jumps * factor)
