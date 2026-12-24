class_name TransformState
extends EnemyState
## Босс падает на колено и поднимается в новом облике.

const DURATION := 2.4
const SHOCK_RADIUS := 12.0

var _time_left := 0.0
var _changed := false


func enter(_params: Dictionary) -> void:
	_time_left = DURATION
	_changed = false
	enemy.model.kneeling = true


func exit() -> void:
	enemy.attack_cooldown = 0.4


func physics_update(delta: float) -> void:
	_time_left -= delta
	if not _changed and _time_left <= DURATION * 0.5:
		_changed = true
		enemy.model.kneeling = false
		(enemy as Boss).next_stage()
		Fx.burst(enemy.get_parent(), enemy.center(), enemy.data.color, 7.0, 0.7)
		Fx.shockwave(enemy.get_parent(), enemy.global_position, enemy.data.color, SHOCK_RADIUS)
		EventBus.impact.emit(enemy.global_position, 1.0)
	if _time_left <= 0.0:
		machine.transition(&"Chase")
