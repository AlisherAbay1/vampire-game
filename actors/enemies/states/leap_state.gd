class_name LeapState
extends EnemyState
## Полёт по дуге к месту, где стоял игрок.

const WARNING := Color(1.0, 0.25, 0.1)

var _attack: LeapAttack
var _time_left := 0.0
var _velocity := Vector3.ZERO


func enter(params: Dictionary) -> void:
	_attack = params.attack
	_time_left = _attack.flight_time
	_velocity = enemy.to_target() / _attack.flight_time
	enemy.velocity.y = Enemy.GRAVITY * _attack.flight_time * 0.5
	var warning := Hazard.new()
	warning.radius = _attack.landing_radius
	warning.delay = _attack.flight_time
	warning.color = WARNING
	warning.place(enemy.get_parent(), enemy.target.global_position)


func physics_update(delta: float) -> void:
	enemy.move_velocity = _velocity
	_time_left -= delta
	if _time_left > 0.0:
		return
	Fx.shockwave(enemy.get_parent(), enemy.global_position, WARNING, _attack.landing_radius)
	if enemy.to_target().length() <= _attack.landing_radius + 0.4:
		enemy.target.take_hit(_attack.hit(enemy))
	machine.transition(&"Chase")
