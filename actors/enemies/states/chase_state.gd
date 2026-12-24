class_name ChaseState
extends EnemyState
## Идёт к жертве и выбирает атаку по расстоянию.

## Слуга без дела держится рядом с хозяином.
const ESCORT_DISTANCE := 5.0


func physics_update(delta: float) -> void:
	if enemy.target.is_dead():
		return
	var distance := enemy.senses.target_distance()
	if enemy.allegiance.is_escorting():
		if distance > ESCORT_DISTANCE:
			enemy.mover.approach(delta)
		return
	if enemy.senses.in_attack_range(distance):
		enemy.face(enemy.senses.to_target(), delta * 10.0)
		enemy.mover.hover()
		if enemy.attack_cooldown <= 0.0:
			machine.transition(&"Windup", {"attack": enemy.senses.pick_attack(distance)})
		return
	enemy.mover.approach(delta)
