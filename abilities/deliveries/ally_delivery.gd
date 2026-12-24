class_name AllyDelivery
extends AbilityDelivery
## Призывает настоящее существо, которое сражается за вампира своими атаками.
## Природа другой способности меняет и облик существа, и его удары.

@export var form: EnemyData
@export var count := 1
@export var seconds := 20.0
@export var distance := 6.0
## На сколько градусов в сторону от взгляда встаёт: так звери не падают друг на друга.
@export var bearing_degrees := 0.0
## Удар при появлении.
@export var landing_radius := 5.0


func cast(context: CastContext) -> void:
	var strength := context.damage / context.ability.damage
	var creature := InfusedForm.of(form, essences)
	var fuse := LandingFuse.new(self, context, count)
	for i in count:
		var at := _place(i, context)
		context.caster.necromancer.serve(creature, at + Vector3.UP * 0.1, seconds, strength)
		Fx.shockwave(context.world(), at, context.color(), landing_radius, context.accent())
		creature.erupt(context.world(), at, landing_radius * 0.7)
		EventBus.impact.emit(at, 0.7)
		context.strike_area(at, landing_radius, 1.0, 12.0)
		fuse.fire(at)


func role() -> Role:
	return Role.VESSEL


func lands() -> bool:
	return true


func landings() -> int:
	return 1


## Чужая сила бьёт там, где встаёт существо.
func accepts(part: AbilityDelivery) -> bool:
	return part.lands() and part.role() != Role.VESSEL


func _place(index: int, context: CastContext) -> Vector3:
	var turn := (index - (count - 1) * 0.5) * 0.7 + deg_to_rad(bearing_degrees)
	var away := 0.0 if context.is_remote() and count == 1 else distance
	var place := context.position() + context.forward().rotated(Vector3.UP, turn) * away
	return Surface.below(context.space(), place)


func _grow(factor: float) -> void:
	seconds *= factor
	landing_radius *= factor
