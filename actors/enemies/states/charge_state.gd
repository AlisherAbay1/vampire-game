class_name ChargeState
extends EnemyState
## Бросок по прямой. Задевает жертву один раз.

var _attack: ChargeAttack
var _dir := Vector3.ZERO
var _time_left := 0.0
var _landed := false


func enter(params: Dictionary) -> void:
	_attack = params.attack
	_dir = enemy.senses.to_target().normalized()
	if enemy.mover.airborne:
		_dir = (enemy.target.global_position - enemy.global_position).normalized()
	_time_left = (enemy.senses.to_target().length() + _attack.overshoot) / _attack.speed
	_landed = false


func physics_update(delta: float) -> void:
	enemy.face(_dir, 1.0)
	enemy.mover.wanted = _dir * _attack.speed
	if not _landed and enemy.senses.target_distance() <= _attack.width + enemy.data.radius:
		_landed = true
		var center := enemy.senses.target_point()
		SpellFx.slashes(enemy.get_parent(), center, enemy.data.color, 1.8, 5)
		enemy.target.take_hit(_attack.hit(enemy))
	_time_left -= delta
	if _time_left <= 0.0 or enemy.is_on_wall():
		machine.transition(&"Chase")
