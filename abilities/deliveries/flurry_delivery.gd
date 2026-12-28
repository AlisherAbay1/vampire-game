class_name FlurryDelivery
extends AbilityDelivery
## Серия ударов клинком или ладонями перед собой.

enum Look { BLADE, PALMS, STARS }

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
		# Каждый удар идёт навстречу предыдущему, последний размашистее всех.
		var tilt := (
			randf_range(0.2, 0.9) * (1.0 if index % 2 else -1.0) + (PI if index % 2 else 0.0)
		)
		var size := reach * (1.0 if index == hits - 1 else 0.72)
		var eyes := from + Vector3.UP * 1.35
		Slash.cut(context.world(), eyes, forward, tilt, context.color(), size)
		if look == Look.STARS:
			Slash.cut(context.world(), eyes, forward, tilt + 0.5, context.accent(), size * 0.8)
			Fx.sparks(context.world(), center, context.color(), 1.6)
	context.shake(0.12)
	var share := finisher if index == hits - 1 else 1.0
	for enemy in Targeting.in_cone(
		context.tree(), from, forward, reach, deg_to_rad(half_angle_degrees)
	):
		context.strike(enemy, share, forward * push * share)


func family() -> Family:
	return Family.BLADE


func strikes() -> float:
	return hits - 1.0 + finisher


func shortened() -> AbilityDelivery:
	var copy: FlurryDelivery = super()
	copy.hits = 2
	return copy


func _grow(factor: float) -> void:
	hits = ceili(hits * factor)
	reach *= factor
