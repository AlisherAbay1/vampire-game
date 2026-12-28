class_name WindedState
extends EnemyState
## Босс выдохся после коронного приёма или трёх идеальных уклонений вампира: стоит на колене,
## не бьёт и раскрыт. Это награда за то, что вампир выжил, и время бить самому.

const DURATION := 3.4

var _time_left := 0.0


func enter(_params: Dictionary) -> void:
	_time_left = DURATION
	enemy.model.kneeling = true
	(enemy as Boss).guard.open()
	EventBus.notice.emit("Босс выдохся: бей!", enemy.data.color.lightened(0.3))
	Fx.dust(enemy.get_parent(), enemy.global_position, enemy.data.radius * 3.0, Blast.DUST)


func exit() -> void:
	enemy.model.kneeling = false
	(enemy as Boss).guard.close()
	enemy.attack_cooldown = 0.6


func physics_update(delta: float) -> void:
	enemy.mover.hover()
	_time_left -= delta
	if _time_left <= 0.0:
		machine.transition(&"Chase")
