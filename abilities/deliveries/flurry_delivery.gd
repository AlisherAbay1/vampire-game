class_name FlurryDelivery
extends AbilityDelivery
## Серия ударов клинком или ладонями перед собой.

enum Look { BLADE, PALMS }

@export var hits := 3
@export var interval := 0.18
@export var reach := 5.0
@export var half_angle_degrees := 70.0
@export var push := 2.0
## Последний удар сильнее во столько раз.
@export var finisher := 1.0
@export var look := Look.BLADE


func cast(context: CastContext) -> void:
	context.repeat(hits, interval, _slash.bind(context))


func _slash(index: int, context: CastContext) -> void:
	var from := context.position()
	var forward := context.forward()
	var center := from + forward * reach * 0.5 + Vector3.UP * 1.3
	if look == Look.PALMS:
		SpellFx.palms(context.world(), center, context.color(), context.accent(), forward)
	else:
		SpellFx.slashes(context.world(), center, context.color(), reach * 0.5, 4)
	context.caster.head.shake(0.12)
	var share := finisher if index == hits - 1 else 1.0
	for enemy in Targeting.in_cone(
		context.tree(), from, forward, reach, deg_to_rad(half_angle_degrees)
	):
		context.strike(enemy, share, forward * push * share)


func _grow(factor: float) -> void:
	hits = ceili(hits * factor)
	reach *= factor
