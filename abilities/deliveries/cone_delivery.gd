class_name ConeDelivery
extends AbilityDelivery
## Удар сектором перед вампиром.

enum Look { ICE, BLAST, FORCE, CLAWS }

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
		if look == Look.FORCE:
			SpellFx.force_cone(
				context.world(),
				from + Vector3.UP * 1.1,
				forward,
				reach,
				context.color(),
				context.accent()
			)
		elif look == Look.CLAWS:
			var eyes := from + Vector3.UP * 1.3
			Slash.claws(context.world(), eyes, forward, context.color(), reach)
		else:
			SpellFx.fire_cone(
				context.world(), from + Vector3.UP, forward, reach, half_angle, context.paint
			)
		Fx.runes(
			context.world(),
			context.hand() + forward * 0.6,
			context.color(),
			context.accent(),
			0.55,
			0.35,
			context.look_direction()
		)
		context.shake(0.4)
	for enemy in Targeting.in_cone(context.tree(), from, forward, reach, half_angle):
		context.strike(enemy, 1.0, forward * push)


func family() -> Family:
	return Family.RAY


func _grow(factor: float) -> void:
	reach *= factor
	half_angle_degrees = minf(half_angle_degrees * factor, 80.0)
