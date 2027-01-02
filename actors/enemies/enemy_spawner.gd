class_name EnemySpawner
extends Node
## Создаёт врагов и знакомит их с миром. Кого и когда звать, решает не он, а HuntDirector.

## Каждый следующий босс немного крепче, но бьёт так же: вместо урона у него
## больше повадок и приёмов мастерства.
const BOSS_TOUGHNESS_STEP := 0.5
## Слабее третьего по счёту босса владыка не бывает, как бы рано до него ни дошли.
const OVERLORD_RANK := 2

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

## Что толпа знает сообща.
@onready var mind: PackMind = $Mind


func spawn(data: EnemyData, at: Vector3) -> Enemy:
	var enemy: Enemy = enemy_scene.instantiate()
	enemy.data = data
	enemy.toughness = toughness
	_place(enemy, at)
	return enemy


## Призрак существа: облик и удары те же, но рассыпается от первой раны и ничего не оставляет.
func spawn_phantom(data: EnemyData, at: Vector3, might: float, seconds: float) -> Enemy:
	var shade: EnemyData = data.duplicate()
	shade.health = 1.0
	shade.habits = []
	shade.attacks = data.attacks.filter(
		func(attack: EnemyAttack) -> bool: return attack.is_harmful() and attack.title == ""
	)
	var phantom := spawn(shade, at)
	phantom.might = might
	phantom.haunt(seconds)
	return phantom


func spawn_boss(data: BossData, at: Vector3) -> Boss:
	var rank := _bosses_spawned
	_bosses_spawned += 1
	return _bring_boss(data, at, rank, rank)


## Владыка места в общей очереди не стоит: он крепче любого, кто уже выходил,
## а повадок у него столько, сколько земель у вампира.
func spawn_overlord(data: BossData, at: Vector3, lands: int) -> Boss:
	return _bring_boss(data, at, maxi(_bosses_spawned, OVERLORD_RANK) + lands, lands)


func _bring_boss(data: BossData, at: Vector3, rank: int, traits: int) -> Boss:
	var boss: Boss = boss_scene.instantiate()
	boss.boss_data = data
	boss.rank = rank
	boss.toughness = 1.0 + BOSS_TOUGHNESS_STEP * rank
	boss.traits = TraitDeck.deal(traits)
	_place(boss, at)
	EventBus.boss_appeared.emit(boss)
	return boss


## Место на улице не слишком близко к игроку и не слишком далеко от него.
func random_point() -> Vector3:
	var near := city.streets_around(player.global_position, min_distance, max_distance)
	return city.street_points.pick_random() if near.is_empty() else near.pick_random()


func _place(enemy: Enemy, at: Vector3) -> void:
	enemy.spawner = self
	enemy.position = at
	get_parent().add_child(enemy)
