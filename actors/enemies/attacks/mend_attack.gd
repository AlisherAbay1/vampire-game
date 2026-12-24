class_name MendAttack
extends EnemyAttack
## Лечит монстров вокруг. Лекаря стоит убить первым.

@export var radius := 14.0
@export var share := 0.25


func is_harmful() -> bool:
	return false


func suits_thralls() -> bool:
	return false


func needs_sight() -> bool:
	return false


func sound() -> StringName:
	return &"cast_magic"


func strike(enemy: Enemy) -> void:
	Fx.shockwave(enemy.get_parent(), enemy.global_position, enemy.data.color, radius)
	for friend in Targeting.in_radius(enemy.get_tree(), enemy.global_position, radius):
		if friend.is_alive() and not friend.can_be_absorbed():
			friend.health.heal(friend.health.maximum * share)
			Fx.pillar(
				enemy.get_parent(), friend.global_position, enemy.data.color, Color.WHITE, 0.6, 4.0
			)
