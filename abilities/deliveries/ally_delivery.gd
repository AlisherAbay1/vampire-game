class_name AllyDelivery
extends AbilityDelivery
## Призывает настоящее существо, которое сражается за вампира своими атаками.
## Природа другой способности меняет и облик существа, и его удары,
## а вложенную силу оно применяет само (BeastVoice).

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
	for i in count:
		var at := _place(i, context)
		var beast := context.caster.necromancer.serve(
			creature, at + Vector3.UP * 0.1, seconds, strength
		)
		if not payload.is_empty():
			beast.add_child(BeastVoice.new(self, context))
		Fx.shockwave(context.world(), at, context.color(), landing_radius, context.accent())
		creature.erupt(context.world(), at, landing_radius * 0.7)
		EventBus.impact.emit(at, 0.7)
		context.strike_area(at, landing_radius, 1.0, 12.0)


func landings() -> int:
	return 1


## Второй зверь не встаёт рядом, а сливается с первым: одно тело, приёмы обоих.
func absorb(other: AbilityDelivery, _own: AbilityData, _added: AbilityData) -> bool:
	if other is not AllyDelivery:
		return false
	form = form.duplicate()
	form.attacks = form.attacks + other.form.attacks
	form.health += other.form.health * 0.6
	seconds = maxf(seconds, other.seconds)
	power += other.power * 0.5
	return true


func _place(index: int, context: CastContext) -> Vector3:
	var turn := (index - (count - 1) * 0.5) * 0.7 + deg_to_rad(bearing_degrees)
	var away := 0.0 if context.is_remote() and count == 1 else distance
	var place := context.position() + context.forward().rotated(Vector3.UP, turn) * away
	return Surface.below(context.space(), place)


func role() -> Role:
	return Role.SERVANT


func strikes() -> float:
	return count * seconds * 0.5


## С чужим ударом зверь на миг падает с неба.
func shortened() -> AbilityDelivery:
	var drop := SkyStrikeDelivery.new()
	drop.look = SkyStrike.Look.BEAST
	drop.radius = 4.0
	drop.delay = 0.5
	drop.reach = 12.0
	return drop


func _grow(factor: float) -> void:
	seconds *= factor
	landing_radius *= factor
