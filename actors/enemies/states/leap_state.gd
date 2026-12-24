class_name LeapState
extends EnemyState
## Полёт по дуге к месту, где стояла жертва.

const WARNING := Color(1.0, 0.25, 0.1)

var _attack: LeapAttack
var _time_left := 0.0
var _velocity := Vector3.ZERO


func enter(params: Dictionary) -> void:
	_attack = params.attack
	_time_left = _attack.flight_time
	_velocity = enemy.senses.to_target() / _attack.flight_time
	var rise := enemy.target.global_position.y - enemy.global_position.y
	# Запас высоты, чтобы перемахнуть через край крыши.
	rise += 1.0 if rise > 1.0 else 0.0
	enemy.velocity.y = (rise / _attack.flight_time + EnemyMover.GRAVITY * _attack.flight_time * 0.5)
	enemy.mover.airborne = false
	var warning := Hazard.new()
	warning.radius = _attack.landing_radius
	warning.delay = _attack.flight_time
	warning.color = WARNING
	warning.place(enemy.get_parent(), enemy.target.global_position)


func exit() -> void:
	enemy.mover.airborne = enemy.data.travel == EnemyData.Travel.AIR


func physics_update(delta: float) -> void:
	enemy.mover.wanted = _velocity
	_time_left -= delta
	if _time_left > 0.0:
		return
	EventBus.impact.emit(enemy.global_position, clampf(enemy.data.radius * 0.7, 0.25, 0.9))
	Fx.shockwave(enemy.get_parent(), enemy.global_position, WARNING, _attack.landing_radius)
	enemy.data.erupt(enemy.get_parent(), enemy.global_position, _attack.landing_radius * 0.7)
	if enemy.senses.target_distance() <= _attack.landing_radius + 0.4:
		enemy.target.take_hit(_attack.hit(enemy))
	machine.transition(&"Chase")
