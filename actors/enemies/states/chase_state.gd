class_name ChaseState
extends EnemyState
## Идёт к игроку и выбирает атаку по расстоянию.


func physics_update(delta: float) -> void:
	if enemy.target.is_dead():
		return
	var distance := enemy.target_distance()
	if enemy.in_attack_range(distance) and enemy.sees_target():
		enemy.face(enemy.to_target(), delta * 10.0)
		enemy.mover.hover()
		if enemy.attack_cooldown <= 0.0:
			machine.transition(&"Windup", {"attack": enemy.pick_attack(distance)})
		return
	enemy.mover.approach(delta)
