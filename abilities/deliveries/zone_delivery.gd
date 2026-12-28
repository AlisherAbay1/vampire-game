class_name ZoneDelivery
extends AbilityDelivery
## Область, которая действует на всех внутри несколько секунд. Вложенную силу выпускает
## из себя раз за разом: смерч мечет молнии, вьюга растит лёд.

@export var around_self := false
@export var reach := 26.0
@export var radius := 5.0
@export var duration := 4.0
@export var tick := 0.5
## Стягивает к центру с такой силой.
@export var pull := 0.0
## Уползает вперёд с такой скоростью.
@export var drift := 0.0
@export var look := Zone.Look.MIST
## Как часто из области вырывается вложенная сила.
@export var payload_every := 1.2


func cast(context: CastContext) -> void:
	var zone := Zone.new()
	zone.radius = radius
	zone.duration = duration
	zone.tick = tick
	zone.color = context.color()
	zone.look = look
	zone.accent = context.accent()
	zone.matter = Matter.of(context.paint)
	zone.drift = context.forward() * drift
	zone.follow = context.caster if around_self and not context.is_remote() else null
	var count := [0]
	var pause := maxi(roundi(payload_every / tick), 1)
	zone.on_tick = func(center: Vector3) -> void:
		_affect(center, context)
		if not payload.is_empty() and count[0] % pause == 0:
			var part := payload[count[0] / pause % payload.size()]
			part.cast(context.landed(part, _somewhere(center, context)))
		count[0] += 1
	var at := context.position() if around_self else context.landing_point(reach)
	zone.place(context.world(), at)


func landings() -> int:
	return 1


func _affect(center: Vector3, context: CastContext) -> void:
	for enemy in Targeting.in_radius(context.tree(), center, radius):
		var to := center - enemy.global_position
		to.y = 0.0
		context.strike(enemy, 1.0, to.limit_length(1.0) * pull)


func family() -> Family:
	return Family.FIELD


func strikes() -> float:
	return duration / tick * 0.7


func shortened() -> AbilityDelivery:
	var copy: ZoneDelivery = super()
	copy.around_self = false
	copy.reach = 9.0
	copy.radius = minf(copy.radius, 3.5)
	copy.duration = 1.6
	copy.pull *= 0.5
	return copy


## Под ногами случайной жертвы, а без жертв просто внутри области.
func _somewhere(center: Vector3, context: CastContext) -> Vector3:
	var victims := Targeting.in_radius(context.tree(), center, radius)
	if not victims.is_empty():
		return victims.pick_random().global_position
	return center + Vector3.FORWARD.rotated(Vector3.UP, randf() * TAU) * sqrt(randf()) * radius


func _grow(factor: float) -> void:
	radius *= factor
	duration *= factor
