class_name BeamDelivery
extends AbilityDelivery
## Луч из ладоней, который идёт за взглядом. Урон наносит каждый тик.

@export var duration := 1.6
@export var reach := 45.0
@export var width := 0.9
@export var tick := 0.2


func cast(context: CastContext) -> void:
	var beam := Beam.new()
	beam.duration = duration
	beam.width = width
	beam.tick = tick
	beam.color = context.color()
	beam.accent = context.accent()
	beam.matter = Matter.of(context.paint)
	beam.bearer = null if context.is_remote() else context.caster
	beam.source = func(_time: float) -> PackedVector3Array:
		return [context.hand(), context.eyes() + context.look_direction() * reach]
	beam.on_tick = func(from: Vector3, to: Vector3) -> void: _burn(from, to, context)
	context.world().add_child(beam)


func active_time() -> float:
	return duration


func _burn(from: Vector3, to: Vector3, context: CastContext) -> void:
	context.shake(0.12)
	var dir := (to - from).normalized()
	for enemy in Targeting.all(context.tree()):
		var closest := Geometry3D.get_closest_point_to_segment(enemy.center(), from, to)
		if enemy.gap_to(closest) <= width:
			context.strike(enemy, 1.0, dir * 3.0)


func family() -> Family:
	return Family.RAY


func strikes() -> float:
	return duration / tick


func shortened() -> AbilityDelivery:
	var copy: BeamDelivery = super()
	copy.duration = 0.45
	copy.tick = 0.15
	return copy


func _grow(factor: float) -> void:
	width *= factor
	duration *= factor
