class_name SupernovaWork
extends Working
## Сверхновая: звезда встаёт перед вампиром, тянет к себе врагов и пьёт их силу.
## Чем больше собрала, тем страшнее вспыхнет.

const HEIGHT := 4.6
const AHEAD := 7.0
const TICK := 0.35
const MOST_CHARGE := 2.5

var _star: Node3D
var _charge := 0.0
var _tick := 0.0
var _count := 0


func _begin() -> void:
	global_position = ground(ahead(AHEAD))
	_star = orb(0.5)
	_star.position.y = HEIGHT
	add_child(_star)
	lamp(_star, 16.0)


func _work(delta: float) -> void:
	_star.scale = _star.scale.lerp(Vector3.ONE * (1.0 + _charge * 1.2), delta * 5.0)
	_tick -= delta
	if _tick > 0.0:
		return
	_tick = TICK
	var top := _star.global_position
	for enemy in foes(global_position, spec.size):
		_count += 1
		_charge = minf(_charge + 0.08, MOST_CHARGE)
		var to := global_position - enemy.global_position
		to.y = 0.0
		hit(enemy, 0.3, to.limit_length(1.0) * 7.0)
		SpellFx.streak(world(), enemy.center(), top, color_of(_count), 0.05, 0.3)


func _finish() -> void:
	var radius := spec.size * (0.8 + _charge * 0.3)
	burst(_star.global_position, 3.0 + _charge)
	for i in 3:
		Fx.shockwave(
			world(), global_position, color_of(i), radius * (0.5 + i * 0.25), color_of(i + 1)
		)
	for i in 8:
		var out := Vector3.FORWARD.rotated(Vector3.UP, TAU * i / 8) * radius * 0.7
		spark(ground(global_position + out) + Vector3.UP * 0.8, 2.2, i)
	context.shake(0.8)
	EventBus.impact.emit(global_position, 1.0)
	hit_area(global_position, radius, 2.0 + _charge * 2.0, 16.0)
