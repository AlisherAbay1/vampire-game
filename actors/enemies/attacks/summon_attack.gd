class_name SummonAttack
extends EnemyAttack
## Зовёт подмогу, если врагов вокруг ещё не слишком много.

@export var minion: EnemyData
@export var count := 3
@export var crowd_limit := 11


func suits_thralls() -> bool:
	return false


func is_harmful() -> bool:
	return false


func sound() -> StringName:
	return &"monster_growl"


func strike(enemy: Enemy) -> void:
	if Targeting.all(enemy.get_tree()).size() > crowd_limit:
		return
	for i in count:
		enemy.spawner.spawn(minion, enemy.spawner.random_point())
