class_name ChaseState
extends EnemyState
## Выбирает атаку по расстоянию, а пока бить рано, двигается. Куда, решает EnemyTactics.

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
	if enemy.attack_cooldown <= 0.0 and enemy.senses.in_attack_range(distance):
		var attack := enemy.senses.pick_attack(distance)
		if enemy.tactics.may_strike(attack):
			enemy.face(enemy.senses.to_target(), delta * 10.0)
			enemy.mover.hover()
			machine.transition(&"Windup", {"attack": attack})
			return
	enemy.tactics.move(distance, delta)
