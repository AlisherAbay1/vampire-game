class_name ZoneDelivery
extends AbilityDelivery
## Область, которая действует на всех внутри несколько секунд.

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
	zone.on_tick = func(center: Vector3) -> void: _affect(center, context)
	var at := context.position() if around_self else context.aim_point(reach)
	zone.place(context.world(), at)


func lands() -> bool:
	return true


func landings() -> int:
	return 1


func _affect(center: Vector3, context: CastContext) -> void:
	for enemy in Targeting.in_radius(context.tree(), center, radius):
		var to := center - enemy.global_position
		to.y = 0.0
		context.strike(enemy, 1.0, to.limit_length(1.0) * pull)


func _grow(factor: float) -> void:
	radius *= factor
	duration *= factor
