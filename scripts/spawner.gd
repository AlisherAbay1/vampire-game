class_name Spawner
extends Node
## Подсылает врагов к вампиру. Чем дольше игра, тем их больше и тем они крепче.
## Каждые boss_every побед выходит босс.

signal score_changed
signal boss_appeared(boss: Boss)
signal boss_defeated

@export var enemy_scene: PackedScene
@export var start_count := 6
@export var max_count := 24
## Раз в столько секунд предел врагов растёт на одного.
@export var growth_seconds := 12.0
@export var spawn_interval := 0.8
@export var min_distance := 18.0
@export var max_distance := 48.0
@export var boss_every := 40
## Сколько обычных врагов остаётся на улицах во время боя с боссом.
@export var count_with_boss := 5

## Тип врага -> вес при случайном выборе.
const WEIGHTS := {
	&"thug": 5.0, &"pyro": 2.5, &"runner": 2.5, &"brute": 1.4,
	&"knight": 1.4, &"storm": 1.2, &"golem": 1.0, &"beast": 1.2,
}

var active := true
## Победы: и убитые, и поглощённые.
var kills := 0
var absorbed := 0
var boss: Boss = null

var _bosses := 0
var _next_boss := 0
var _elapsed := 0.0
var _timer := 0.0

@onready var city: City = $"../City"
@onready var player: Player = $"../Player"


func _ready() -> void:
	_next_boss = boss_every


func _physics_process(delta: float) -> void:
	if not active or player.is_dead:
		return
	_elapsed += delta
	_timer -= delta
	if _timer > 0.0:
		return
	_timer = spawn_interval
	var limit := mini(start_count + int(_elapsed / growth_seconds), max_count)
	if boss:
		limit = mini(limit, count_with_boss + 1)
	if get_tree().get_nodes_in_group("enemies").size() < limit:
		spawn(_random_type(), _random_point())


func kills_to_boss() -> int:
	return maxi(_next_boss - kills, 0)


func spawn(type: StringName, pos: Vector3) -> Enemy:
	var enemy: Enemy = enemy_scene.instantiate()
	enemy.type = type
	enemy.toughness = 1.0 + kills * 0.008
	enemy.position = pos
	enemy.removed.connect(_on_enemy_removed)
	get_parent().add_child(enemy)
	return enemy


func spawn_boss(pos: Vector3) -> Boss:
	var node := enemy_scene.instantiate()
	node.set_script(preload("res://scripts/boss.gd"))
	boss = node as Boss
	boss.toughness = 1.0 + 0.6 * _bosses
	_bosses += 1
	boss.position = pos
	boss.removed.connect(_on_enemy_removed)
	get_parent().add_child(boss)
	boss_appeared.emit(boss)
	return boss


## Подмога по зову босса.
func reinforce(count: int) -> void:
	if get_tree().get_nodes_in_group("enemies").size() > count_with_boss + 6:
		return
	for i in count:
		spawn(&"runner", _random_point())


func _random_type() -> StringName:
	var types: Array[StringName] = []
	var weights := PackedFloat32Array()
	for type: StringName in WEIGHTS:
		if kills >= Enemy.TYPES[type].unlock:
			types.append(type)
			weights.append(WEIGHTS[type])
	return types[RandomNumberGenerator.new().rand_weighted(weights)]


func _random_point() -> Vector3:
	var near: Array[Vector3] = []
	for point in city.street_points:
		var distance := point.distance_to(player.global_position)
		if distance >= min_distance and distance <= max_distance:
			near.append(point)
	var pool := near if not near.is_empty() else city.street_points
	return pool.pick_random()


func _on_enemy_removed(enemy: Enemy, was_absorbed: bool) -> void:
	kills += 1
	if was_absorbed:
		absorbed += 1
	if enemy == boss:
		boss = null
		boss_defeated.emit()
	if active and boss == null and kills >= _next_boss:
		_next_boss += boss_every
		spawn_boss.call_deferred(_random_point())
	score_changed.emit()
