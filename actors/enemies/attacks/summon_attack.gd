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
	if enemy.get_tree().get_nodes_in_group(&"enemies").size() > crowd_limit:
		return
	var spawner: EnemySpawner = enemy.get_tree().get_first_node_in_group(&"spawner")
	for i in count:
		spawner.spawn(minion, spawner.random_point())
