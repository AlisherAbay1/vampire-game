class_name ChaseState
extends EnemyState
## Идёт к игроку и выбирает атаку по расстоянию.


func physics_update(delta: float) -> void:
	if enemy.target.is_dead():
		return
	var distance := enemy.to_target().length()
	if enemy.in_attack_range(distance) and enemy.sees_target():
		enemy.face(enemy.to_target(), delta * 10.0)
		if enemy.attack_cooldown <= 0.0:
			machine.transition(&"Windup", {"attack": enemy.pick_attack(distance)})
		return
	enemy.approach_target(delta)
