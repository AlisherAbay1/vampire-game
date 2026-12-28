class_name FormDelivery
extends AbilityDelivery
## Меняет тело самого вампира на время: рост, руки, кожу, крылья.
## Разные облики уживаются вместе: великан может быть и шестируким.

@export var form: BodyForm
@export var duration := 14.0
## Удар по всем рядом в миг превращения.
@export var burst_radius := 6.0


func cast(context: CastContext) -> void:
	var at := context.position()
	context.caster.body.take_form(form, essences, context, duration)
	context.caster.channels.open(self, context, duration)
	Blast.play(
		context.world(),
		at,
		Matter.of(context.paint),
		context.color(),
		context.accent(),
		burst_radius * 0.6
	)
	Fx.shockwave(context.world(), at, context.color(), burst_radius, context.accent())
	context.strike_area(at, burst_radius)


func active_time() -> float:
	return duration


## Тот же облик второй раз не накладывается, но держится дольше.
func absorb(other: AbilityDelivery, _own: AbilityData, _added: AbilityData) -> bool:
	if other is not FormDelivery or other.form != form:
		return false
	power += other.power
	duration += other.duration * 0.5
	return true


func role() -> Role:
	return Role.BODY


func strikes() -> float:
	return duration * 0.7


func shortened() -> AbilityDelivery:
	return ProjectileDelivery.crescent()


func _grow(factor: float) -> void:
	duration *= factor
	burst_radius *= factor
