class_name MeleeAttack
extends EnemyAttack
## Удар вблизи. Если жертва успела отойти во время замаха, она увернулась.

const TOLERANCE := 0.5

## Показать ударную волну на земле.
@export var shockwave := false


func sound() -> StringName:
	return &"heavy_swing" if shockwave else &"claw_swing"


func strike(enemy: Enemy) -> void:
	if shockwave:
		Fx.shockwave(enemy.get_parent(), enemy.global_position, enemy.data.color, max_distance)
		enemy.data.erupt(enemy.get_parent(), enemy.global_position, max_distance * 0.6)
	if enemy.senses.target_distance() <= max_distance + TOLERANCE:
		enemy.target.take_hit(hit(enemy))
