class_name RingFallWork
extends Working
## Круги небес: небо бьёт кольцами, от середины наружу и обратно, и гонит врагов в центр.

const BEAT := 0.32
const HEIGHT := 14.0

var _ring := 0


func _begin() -> void:
	global_position = ground(context.landing_point(spec.reach))
	Fx.runes(
		world(), global_position + Vector3.UP * 0.1, color(), accent(), spec.size, spec.duration
	)


func _work(_delta: float) -> void:
	if age < 0.45 + _ring * BEAT:
		return
	# Кольца идут наружу, а затем возвращаются: 0 1 2 3 2 1 0.
	var last := spec.amount - 1
	var place := last - absi(last - _ring)
	if place < 0:
		_finish()
		queue_free()
		return
	_fall(place, spec.size * place / maxf(last, 1.0))
	_ring += 1


func _fall(place: int, radius: float) -> void:
	var count := maxi(place * 6, 1)
	var width := spec.size / spec.amount
	for i in count:
		var out := Vector3.FORWARD.rotated(Vector3.UP, TAU * (i + _ring * 0.5) / count) * radius
		var at := ground(global_position + out)
		if matter_of(i + _ring) == Matter.Kind.LIGHTNING:
			Lightning.strike(world(), at + Vector3.UP * HEIGHT, at, color_of(i + _ring), 0.1, 0.3)
		else:
			SpellFx.streak(world(), at + Vector3.UP * HEIGHT, at, color_of(i + _ring), 0.14, 0.3)
		if i % 2 == 0 or count < 4:
			spark(at + Vector3.UP * 0.5, width * 0.8, i / 2 + _ring)
	EventBus.impact.emit(global_position, 0.35)
	var inward := _ring >= spec.amount
	for enemy in foes(global_position, radius + width):
		var to := enemy.global_position - global_position
		to.y = 0.0
		if to.length() + enemy.data.radius >= radius - width:
			hit(enemy, 1.0, to.normalized() * (-9.0 if inward else 3.0) + Vector3.UP * 3.0)


func _finish() -> void:
	burst(global_position + Vector3.UP, spec.size * 0.6)
	hit_area(global_position, spec.size * 0.5, 2.0, 12.0)
