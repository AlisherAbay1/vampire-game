class_name AllyDelivery
extends AbilityDelivery
## Призывает настоящее существо, которое сражается за вампира своими атаками.

@export var form: EnemyData
@export var count := 1
@export var seconds := 20.0
@export var distance := 6.0
## Удар при появлении.
@export var landing_radius := 5.0


func cast(context: CastContext) -> void:
	var strength := context.damage / context.ability.damage
	for i in count:
		var turn := (i - (count - 1) * 0.5) * 0.7
		var place := context.position() + context.forward().rotated(Vector3.UP, turn) * distance
		var at := Surface.below(context.caster.get_world_3d(), place)
		context.caster.necromancer.serve(form, at + Vector3.UP * 0.1, seconds, strength)
		Fx.shockwave(context.world(), at, context.color(), landing_radius, context.accent())
		EventBus.impact.emit(at, 0.7)
		context.strike_area(at, landing_radius, 1.0, 12.0)


func _grow(factor: float) -> void:
	seconds *= factor
	landing_radius *= factor
