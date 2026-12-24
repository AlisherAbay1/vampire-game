class_name WeakenedState
extends EnemyState
## Враг на коленях: его можно поглотить, иначе он придёт в себя.

const RECOVERED_SHARE := 0.5

@export var duration := 6.0

var _time_left := 0.0


func enter(_params: Dictionary) -> void:
	_time_left = duration
	enemy.mover.airborne = false
	enemy.model.kneeling = true
	enemy.hint.visible = true


func exit() -> void:
	enemy.mover.airborne = enemy.data.travel == EnemyData.Travel.AIR
	enemy.model.kneeling = false
	enemy.hint.visible = false


func physics_update(delta: float) -> void:
	# Нулевая длительность означает, что враг уже не поднимется.
	if duration <= 0.0:
		return
	_time_left -= delta
	if _time_left <= 0.0:
		enemy.health.restore(enemy.health.maximum * RECOVERED_SHARE)
		machine.transition(&"Chase")
