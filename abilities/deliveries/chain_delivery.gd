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
	var head := context.caster.head
	var current := Targeting.along_ray(
		context.caster.get_world_3d(), context.tree(), head.eyes(), head.direction(), reach
	)
	if current == null:
		SpellFx.bolt(context.world(), from, context.aim_point(reach), context.color())
		return
	var struck: Array[Enemy] = []
	var limit := jumps + context.level / levels_per_jump
	while current != null and struck.size() < limit:
		struck.append(current)
		SpellFx.bolt(context.world(), from, current.center(), context.color())
		from = current.center()
		context.strike(current)
		current = Targeting.nearest(context.tree(), from, jump_reach, struck)


func _grow(factor: float) -> void:
	reach *= factor
	jump_reach *= factor
	jumps = ceili(jumps * factor)
