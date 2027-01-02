class_name WindupState
extends EnemyState
## Замах, затем удар. За время замаха жертва может увернуться.

var _attack: EnemyAttack
var _time_left := 0.0


func enter(params: Dictionary) -> void:
	_attack = params.attack
	_time_left = _attack.windup
	if _attack.title != "":
		EventBus.notice.emit(_attack.title, enemy.data.color)
	enemy.model.attack(_attack.pose, _attack.windup)
	_attack.prepare(enemy)


func physics_update(delta: float) -> void:
	enemy.mover.hover()
	enemy.face(enemy.senses.to_target(), delta * 4.0)
	_time_left -= delta
	if _time_left > 0.0:
		return
	enemy.attack_cooldown = _attack.cooldown * enemy.tempo()
	enemy.senses.spend(_attack)
	if not enemy.target.is_dead():
		_attack.strike(enemy)
		enemy.tactics.on_struck(_attack)
		EventBus.enemy_struck.emit(enemy, _attack)
	# Атака могла сама сменить состояние, например прыжком.
	if machine.current != self:
		return
	var next := _attack.followup
	if next and not enemy.target.is_dead() and next.fits(enemy.senses.target_distance()):
		enter({"attack": next})
	else:
		machine.transition(&"Chase")
