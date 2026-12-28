class_name SummonAttack
extends EnemyAttack
## Зовёт подмогу, если врагов рядом ещё не слишком много.

## Ближе этого враг считается стоящим рядом.
const NEARBY := 22.0

@export var minion: EnemyData
@export var count := 3
@export var crowd_limit := 11
## Подмога встаёт из земли рядом с тем, кто её звал, а не приходит с улицы.
@export var beside := false
@export var scatter := 3.5


func suits_thralls() -> bool:
	return false


func is_harmful() -> bool:
	return false


func sound() -> StringName:
	return &"monster_growl"


func is_wanted(enemy: Enemy) -> bool:
	var here := enemy.global_position
	return Targeting.in_radius(enemy.get_tree(), here, NEARBY).size() <= crowd_limit


func strike(enemy: Enemy) -> void:
	for i in count:
		if not beside:
			enemy.spawner.spawn(minion, enemy.spawner.random_point())
			continue
		var out := Vector3.FORWARD.rotated(Vector3.UP, TAU * i / count) * scatter
		var at := Surface.below(
			enemy.get_world_3d(), enemy.global_position + out + Vector3.UP * 2.0
		)
		enemy.spawner.spawn(minion, at + Vector3.UP * 0.1).rise_from_ground()
