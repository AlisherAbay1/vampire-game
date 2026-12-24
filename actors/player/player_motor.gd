class_name PlayerMotor
extends Node
## Перемещение: ходьба, бег, прыжок и рывок.

@export var walk_speed := 6.0
@export var sprint_speed := 10.0
@export var jump_velocity := 7.5
@export var gravity := 20.0

var _dash_left := 0.0
var _dash_velocity := Vector3.ZERO
var _dash_width := 1.5
var _dash_hits: Array[Enemy] = []
var _on_dash_hit: Callable

@onready var _player: Player = owner


func is_dashing() -> bool:
	return _dash_left > 0.0


func stop() -> void:
	_player.velocity.x = 0.0
	_player.velocity.z = 0.0


func fall(delta: float) -> void:
	if not _player.is_on_floor():
		_player.velocity.y -= gravity * delta


func walk(input: Vector2, sprinting: bool, jumping: bool, speed_scale: float, delta: float) -> void:
	var dir := world_direction(input)
	var speed := (sprint_speed if sprinting else walk_speed) * speed_scale
	var control := (60.0 if _player.is_on_floor() else 25.0) * delta
	_player.velocity.x = move_toward(_player.velocity.x, dir.x * speed, control)
	_player.velocity.z = move_toward(_player.velocity.z, dir.z * speed, control)
	if jumping and _player.is_on_floor():
		_player.velocity.y = jump_velocity


## Рывок по направлению движения или взгляда. on_hit(enemy, dir) вызывается раз на врага.
func dash(speed: float, time: float, width: float, on_hit: Callable) -> void:
	var dir := world_direction(_player.move_input())
	if dir.length() < 0.1:
		dir = _player.look_forward()
	_dash_velocity = dir.normalized() * speed
	_dash_left = time
	_dash_width = width
	_dash_hits.clear()
	_on_dash_hit = on_hit
	_player.collision_mask &= ~Layers.ENEMIES


func process_dash(delta: float) -> void:
	_dash_left -= delta
	_player.velocity = _dash_velocity
	var dir := _dash_velocity.normalized()
	for enemy in Targeting.in_radius(get_tree(), _player.global_position, _dash_width):
		if enemy in _dash_hits:
			continue
		_dash_hits.append(enemy)
		_on_dash_hit.call(enemy, dir)
		# Сквозь крупную тварь не проскочить.
		if enemy.data.is_big():
			_dash_left = 0.0
	if _dash_left <= 0.0:
		_player.velocity = dir * walk_speed
		_player.collision_mask |= Layers.ENEMIES


func world_direction(input: Vector2) -> Vector3:
	return Vector3(input.x, 0, input.y).rotated(Vector3.UP, _player.rotation.y)
