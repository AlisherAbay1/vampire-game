class_name CoffinDelivery
extends AbilityDelivery
## Обволакивает врагов у прицела песком, держит и сжимает.

@export var reach := 30.0
@export var radius := 3.5
## Сколько врагов хватает разом.
@export var limit := 4
@export var hold := 1.1
@export var hold_status: StatusEffect


func cast(context: CastContext) -> void:
	var point := context.landing_point(reach)
	var victims := Targeting.in_radius(context.tree(), point, radius)
	var fuse := LandingFuse.new(self, context, clampi(victims.size(), 1, limit))
	if victims.is_empty():
		fuse.fire(point)
	for enemy: Enemy in victims.slice(0, limit):
		enemy.status.apply(hold_status, 0.0)
		SpellFx.coffin(enemy, context.color(), hold)
		var crush := enemy.create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
		crush.tween_callback(_crush.bind(enemy, context, fuse)).set_delay(hold)


func landings() -> int:
	return 1


func _crush(enemy: Enemy, context: CastContext, fuse: LandingFuse) -> void:
	fuse.fire(enemy.global_position)
	if enemy.is_dead():
		return
	Blast.play(
		context.world(),
		enemy.center(),
		Matter.of(context.paint),
		context.color(),
		context.accent(),
		1.5 + enemy.data.radius
	)
	Fx.dust(context.world(), enemy.global_position, 1.5 + enemy.data.radius, context.color())
	EventBus.impact.emit(enemy.global_position, 0.4)
	context.strike(enemy)


func family() -> Family:
	return Family.WALL


func strikes() -> float:
	return 2.0


func shortened() -> AbilityDelivery:
	var copy: CoffinDelivery = super()
	copy.hold = 0.5
	return copy


func _grow(factor: float) -> void:
	radius *= factor
	limit = ceili(limit * factor)
