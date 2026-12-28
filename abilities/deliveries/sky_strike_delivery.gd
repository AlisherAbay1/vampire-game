class_name SkyStrikeDelivery
extends AbilityDelivery
## Удары с неба: метеоры, клинки, молнии или один огромный взрыв.

const AIMED_SHARE := 0.6

@export var count := 1
## Разброс вокруг точки прицела.
@export var scatter := 0.0
## Бить вокруг себя, а не в точку прицела.
@export var around_self := false
@export var reach := 40.0
@export var radius := 3.0
@export var delay := 0.8
@export var interval := 0.12
@export var look := SkyStrike.Look.METEOR
@export var push := 6.0


func cast(context: CastContext) -> void:
	var center := context.position() if around_self else context.landing_point(reach)
	var fuse := LandingFuse.new(self, context, count)
	context.repeat(count, interval, _drop.bind(center, context, fuse))


func landings() -> int:
	return 1


func _drop(index: int, center: Vector3, context: CastContext, fuse: LandingFuse) -> void:
	var point := center
	if scatter > 0.0 and (index > 0 or around_self):
		point = _scattered(center, context)
	var strike := SkyStrike.new()
	strike.radius = radius
	strike.delay = delay
	strike.color = context.color()
	strike.accent = context.accent()
	strike.matter = Matter.of(context.paint)
	strike.look = look
	strike.impact = func(place: Vector3) -> void:
		context.shake(clampf(radius * 0.06, 0.1, 0.9))
		context.strike_area(place, radius, 1.0, push)
		fuse.fire(place)
	strike.place(context.world(), point)


## Небо целится: чаще бьёт туда, где стоит враг, иначе в случайное место.
func _scattered(center: Vector3, context: CastContext) -> Vector3:
	var enemies := Targeting.in_radius(context.tree(), center, scatter)
	if not enemies.is_empty() and randf() < AIMED_SHARE:
		return enemies.pick_random().global_position
	var angle := randf() * TAU
	return center + Vector3(cos(angle), 0, sin(angle)) * sqrt(randf()) * scatter


func family() -> Family:
	return Family.SKY


func strikes() -> float:
	return maxf(count * 0.5, 1.0)


func shortened() -> AbilityDelivery:
	var copy: SkyStrikeDelivery = super()
	copy.around_self = false
	copy.count = mini(copy.count, 3)
	copy.radius = minf(copy.radius, 5.0)
	copy.scatter = minf(copy.scatter, 4.0)
	copy.delay = minf(copy.delay, 0.6)
	return copy


func _grow(factor: float) -> void:
	radius *= factor
	if count > 1:
		count = ceili(count * factor)
