class_name Spawner
extends Node
## Подсылает врагов к вампиру. Чем дольше игра, тем их больше.

signal score_changed(kills: int, absorbed: int)

@export var enemy_scene: PackedScene
@export var start_count := 6
@export var max_count := 28
## Раз в столько секунд предел врагов растёт на одного.
@export var growth_seconds := 12.0
@export var spawn_interval := 0.8
@export var min_distance := 18.0
@export var max_distance := 48.0

## Тип врага -> вес при случайном выборе.
const WEIGHTS := {&"thug": 5.0, &"pyro": 2.5, &"runner": 2.5, &"brute": 1.2}

var active := true
var kills := 0
var absorbed := 0
var _elapsed := 0.0
var _timer := 0.0

@onready var city: City = $"../City"
@onready var player: Player = $"../Player"


func _physics_process(delta: float) -> void:
	if not active or player.is_dead:
		return
	_elapsed += delta
	_timer -= delta
	if _timer > 0.0:
		return
	_timer = spawn_interval
	var limit := mini(start_count + int(_elapsed / growth_seconds), max_count)
	if get_tree().get_nodes_in_group("enemies").size() < limit:
		spawn(_random_type(), _random_point())


func spawn(type: StringName, pos: Vector3) -> Enemy:
	var enemy: Enemy = enemy_scene.instantiate()
	enemy.type = type
	enemy.position = pos
	enemy.removed.connect(_on_enemy_removed)
	get_parent().add_child(enemy)
	return enemy


func _random_type() -> StringName:
	var types := WEIGHTS.keys()
	var weights := PackedFloat32Array(WEIGHTS.values())
	return types[RandomNumberGenerator.new().rand_weighted(weights)]


func _random_point() -> Vector3:
	var near: Array[Vector3] = []
	for point in city.street_points:
		var distance := point.distance_to(player.global_position)
		if distance >= min_distance and distance <= max_distance:
			near.append(point)
	var pool := near if not near.is_empty() else city.street_points
	return pool.pick_random()


func _on_enemy_removed(_enemy: Enemy, was_absorbed: bool) -> void:
	if was_absorbed:
		absorbed += 1
	else:
		kills += 1
	score_changed.emit(kills, absorbed)
