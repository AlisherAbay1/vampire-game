class_name MendAttack
extends EnemyAttack
## Лечит монстров вокруг. Лекаря стоит убить первым.

@export var radius := 14.0
@export var share := 0.25
## Лечить принимается, когда рядом есть кто-то с такой долей здоровья.
@export var urgency := 0.75


func is_harmful() -> bool:
	return false


func suits_thralls() -> bool:
	return false


func needs_sight() -> bool:
	return false


func sound() -> StringName:
	return &"cast_magic"


## Здоровых не лечит, а бьёт вместо этого сам.
func is_wanted(enemy: Enemy) -> bool:
	return _patients(enemy).any(func(friend: Enemy) -> bool: return friend.health.share() < urgency)


func strike(enemy: Enemy) -> void:
	Fx.shockwave(enemy.get_parent(), enemy.global_position, enemy.data.color, radius)
	for friend in _patients(enemy):
		friend.health.heal(friend.health.maximum * share)
		Fx.pillar(
			enemy.get_parent(), friend.global_position, enemy.data.color, Color.WHITE, 0.6, 4.0
		)


func _patients(enemy: Enemy) -> Array[Enemy]:
	return Targeting.in_radius(enemy.get_tree(), enemy.global_position, radius).filter(
		func(friend: Enemy) -> bool: return friend.is_alive() and not friend.can_be_absorbed()
	)
