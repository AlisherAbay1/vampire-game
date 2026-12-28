class_name PlayerMotor
extends StateMachine
## Передвижение вампира: автомат состояний Walk, WallRun, Dash и Bat.
## Здесь общие настройки и то, что состояния делят между собой.

signal jumped
signal landed(fall_speed: float)

@export var walk_speed := 6.0
@export var sprint_speed := 10.0
@export var jump_velocity := 8.2
@export var gravity := 20.0
## Сколько раз можно прыгнуть, не касаясь земли.
@export var air_jumps := 1

@export_group("Стены")
@export var wall_run_speed := 12.0
@export var climb_speed := 11.0
## Сколько секунд можно бежать по стенам без передышки.
@export var wall_time := 2.6

@export_group("Летучая мышь")
@export var bat_speed := 16.0
@export var bat_time := 5.0
@export var bat_cooldown := 9.0

var wall_time_left := 0.0
var jumps_left := 0
var bat_cooldown_left := 0.0

@onready var _player: Player = owner


func _physics_process(delta: float) -> void:
	bat_cooldown_left = maxf(bat_cooldown_left - delta, 0.0)


func is_dashing() -> bool:
	return is_in(&"Dash")


func is_bat() -> bool:
	return is_in(&"Bat")


## Просит ли игрок превратиться в летучую мышь и может ли.
func wants_bat() -> bool:
	return Input.is_action_just_pressed(&"bat") and bat_cooldown_left <= 0.0


## Можно ли сейчас бить и применять силы.
func leaves_hands_free() -> bool:
	return not (is_dashing() or is_bat())


## Вампир занялся другим: отпускает стену. Иначе потом он прыгнул бы с пустого места.
func let_go() -> void:
	if is_in(&"WallRun"):
		transition(&"Walk", {"wall_pause": WalkState.WALL_PAUSE})


func stop() -> void:
	_player.velocity.x = 0.0
	_player.velocity.z = 0.0


func fall(delta: float, share := 1.0) -> void:
	if not _player.is_on_floor():
		_player.velocity.y -= gravity * share * delta


func speed_scale() -> float:
	return _player.buffs.speed_scale() * _player.status.speed_scale() * _player.stats.speed_scale()


## Восстанавливает прыжки и силы на бег по стенам.
func refresh_air() -> void:
	jumps_left = air_jumps + int(Profile.bonus(UpgradeData.Effect.AIR_JUMPS))
	wall_time_left = wall_time + Profile.bonus(UpgradeData.Effect.WALL_TIME)


func jump(boost := 1.0) -> void:
	_player.velocity.y = jump_velocity * boost * _player.stats.jump_scale() * _player.body.jump
	jumped.emit()


## Рывок по направлению движения или взгляда, если way не задан.
## on_hit(enemy, dir) вызывается раз на врага.
func dash(speed: float, time: float, width: float, on_hit: Callable, way := Vector3.ZERO) -> void:
	if way == Vector3.ZERO:
		way = dash_direction()
	transition(&"Dash", {"velocity": way * speed, "time": time, "width": width, "on_hit": on_hit})


func dash_direction() -> Vector3:
	var dir := world_direction(_player.move_input())
	return _player.look_forward() if dir.length() < 0.1 else dir.normalized()


## Стена рядом в этом направлении: {position, normal} или пустой словарь.
func wall_towards(dir: Vector3, reach := 0.95) -> Dictionary:
	var from := _player.global_position + Vector3.UP * 0.9
	var query := PhysicsRayQueryParameters3D.create(from, from + dir * reach, Layers.WORLD)
	var hit := _player.get_world_3d().direct_space_state.intersect_ray(query)
	return hit if not hit.is_empty() and absf(hit.normal.y) < 0.35 else {}


func world_direction(input: Vector2) -> Vector3:
	return Vector3(input.x, 0, input.y).rotated(Vector3.UP, _player.rotation.y)
