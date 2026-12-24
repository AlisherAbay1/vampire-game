class_name MeleeAttack
extends EnemyAttack
## Удар вблизи. Если игрок успел отойти во время замаха, он увернулся.

const TOLERANCE := 0.5

## Показать ударную волну на земле.
@export var shockwave := false


func sound() -> StringName:
	return &"heavy_swing" if shockwave else &"claw_swing"


func strike(enemy: Enemy) -> void:
	if shockwave:
		Fx.shockwave(enemy.get_parent(), enemy.global_position, enemy.data.color, max_distance)
	if enemy.target_distance() <= max_distance + TOLERANCE:
		enemy.target.take_hit(hit(enemy))
