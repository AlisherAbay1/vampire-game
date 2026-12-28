class_name EnemySpawner
extends Node
## Создаёт врагов и знакомит их с миром. Кого и когда звать, решает не он, а HuntDirector.

## Каждый следующий босс крепче и бьёт сильнее: вампир к нему тоже вырос.
const BOSS_TOUGHNESS_STEP := 1.0
const BOSS_MIGHT := 1.15
const BOSS_MIGHT_STEP := 0.3

@export var enemy_scene: PackedScene
@export var boss_scene: PackedScene

@export_group("Расстояние до игрока")
@export var min_distance := 18.0
@export var max_distance := 48.0

@export_group("Связи")
@export var city: City
@export var player: Player

## Во сколько раз крепче обычного новые враги.
var toughness := 1.0

var _bosses_spawned := 0


func spawn(data: EnemyData, at: Vector3) -> Enemy:
	var enemy: Enemy = enemy_scene.instantiate()
	enemy.data = data
	enemy.toughness = toughness
	_place(enemy, at)
	return enemy


func spawn_boss(data: BossData, at: Vector3) -> Boss:
	var boss: Boss = boss_scene.instantiate()
	boss.boss_data = data
	boss.toughness = 1.0 + BOSS_TOUGHNESS_STEP * _bosses_spawned
	boss.might = BOSS_MIGHT + BOSS_MIGHT_STEP * _bosses_spawned
	_bosses_spawned += 1
	_place(boss, at)
	EventBus.boss_appeared.emit(boss)
	return boss


## Место на улице не слишком близко к игроку и не слишком далеко от него.
func random_point() -> Vector3:
	var near := city.street_points.filter(
		func(point: Vector3) -> bool:
			var distance := point.distance_to(player.global_position)
			return distance >= min_distance and distance <= max_distance
	)
	return city.street_points.pick_random() if near.is_empty() else near.pick_random()


func _place(enemy: Enemy, at: Vector3) -> void:
	enemy.spawner = self
	enemy.position = at
	get_parent().add_child(enemy)
