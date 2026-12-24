class_name ConeDelivery
extends AbilityDelivery
## Удар сектором перед вампиром.

enum Look { ICE, BLAST }

@export var reach := 12.0
@export var half_angle_degrees := 34.0
@export var push := 0.0
@export var look := Look.BLAST


func cast(context: CastContext) -> void:
	var from := context.position()
	var forward := context.forward()
	var half_angle := deg_to_rad(half_angle_degrees)
	if look == Look.ICE:
		SpellFx.ice_wave(context.world(), from, forward, reach, half_angle)
	else:
		SpellFx.cone_blast(
			context.world(), from + Vector3.UP, forward, reach, half_angle, context.color()
		)
		Fx.runes(
			context.world(),
			context.hand() + forward * 0.6,
			context.color(),
			context.accent(),
			1.1,
			0.45,
			context.caster.head.direction()
		)
		context.caster.head.shake(0.4)
	for enemy in Targeting.in_cone(context.tree(), from, forward, reach, half_angle):
		context.strike(enemy, 1.0, forward * push)


func _grow(factor: float) -> void:
	reach *= factor
	half_angle_degrees = minf(half_angle_degrees * factor, 80.0)
