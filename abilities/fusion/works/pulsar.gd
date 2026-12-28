class_name PulsarWork
extends Working
## Пульсар: шар улетает в толпу, застывает и бьётся, как сердце.
## Один удар сгоняет врагов к себе, следующий разбрасывает.

const FLIGHT := 0.35
const BEAT := 0.75
## Висит над головами, чтобы толпа его не закрывала.
const HEIGHT := 3.4

var _from := Vector3.ZERO
var _to := Vector3.ZERO
var _core: Node3D
var _beats := 0


func _begin() -> void:
	_from = context.hand()
	_to = context.landing_point(spec.reach)
	_to.y = ground(_to).y + HEIGHT
	global_position = _from
	_core = orb(0.55)
	add_child(_core)
	lamp(_core, 12.0)


func _work(_delta: float) -> void:
	global_position = _from.lerp(_to, minf(age / FLIGHT, 1.0))
	var beating := (age - FLIGHT) / BEAT
	_core.scale = Vector3.ONE * (1.1 + 0.6 * pow(maxf(fposmod(beating, 1.0), 0.0), 3.0))
	if beating >= _beats:
		_beat()
		_beats += 1


func _beat() -> void:
	var drawing := _beats % 2 == 0
	var floor_at := ground(global_position)
	Fx.shockwave(world(), floor_at, color_of(_beats), spec.size, color_of(_beats + 1))
	spark(global_position, spec.size * 0.45, _beats)
	if drawing:
		for i in 10:
			var rim := Vector3.FORWARD.rotated(Vector3.UP, TAU * i / 10) * spec.size
			SpellFx.streak(world(), global_position + rim, global_position, color(), 0.05, 0.35)
	EventBus.impact.emit(global_position, 0.25)
	for enemy in foes(global_position, spec.size):
		var to := global_position - enemy.global_position
		to.y = 0.0
		hit(enemy, 1.0, to.normalized() * (13.0 if drawing else -15.0))


func _finish() -> void:
	burst(global_position, spec.size * 0.8)
