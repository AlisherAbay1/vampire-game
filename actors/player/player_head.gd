class_name PlayerHead
extends Camera3D
## Взгляд игрока: поворот мышью, тряска, угол обзора и прицеливание.
## Камера плывёт между шагами физики, а прицел считается от настоящего места глаз.

const EYES := 1.68
const FALLEN := 0.35
const HEADROOM := 0.5
const BASE_FOV := 78.0
const DASH_FOV := 100.0
const HAND := Vector3(-0.25, -0.2, -0.7)

@export var sensitivity := 0.0025

## Крен при беге по стене и в полёте.
var lean := 0.0
## Во сколько раз вампир выше обычного.
var height := 1.0

## Высота глаз над землёй.
var _eye := EYES
var _smoother := StepSmoother.new()
var _shake := 0.0
var _dip := 0.0
var _tilt := 0.0
var _roll := 0.0
var _roll_speed := 0.0

@onready var arms: FirstPersonArms = $Arms
@onready var _body: Node3D = get_parent()


func begin_step() -> void:
	_smoother.begin_step(_body.global_position)


## Насколько камера сейчас отстаёт от тела.
func lag() -> Vector3:
	return _smoother.lag(_body.global_position)


func look(relative: Vector2) -> void:
	var turn: float = sensitivity * Profile.settings.sensitivity
	_body.rotation.y -= relative.x * turn
	rotation.x = clampf(rotation.x - relative.y * turn, -1.5, 1.5)
	arms.look(relative)


func shake(amount: float) -> void:
	_shake = minf(_shake + amount, 1.0)


## Толчок наклона: голова идёт за ударом и пружиной возвращается.
func punch(amount: float) -> void:
	_roll_speed -= amount * 22.0


## Приседание при приземлении: чем выше упал, тем глубже.
func dip(fall_speed: float) -> void:
	_dip = clampf(fall_speed * 0.018, 0.0, 0.5)
	if fall_speed > 14.0:
		shake(0.35)


func update(speed: float, dashing: bool, fallen: bool, delta: float) -> void:
	_shake = move_toward(_shake, 0.0, delta * 1.8)
	h_offset = randf_range(-0.12, 0.12) * _shake * _shake
	v_offset = randf_range(-0.12, 0.12) * _shake * _shake
	var wanted := DASH_FOV if dashing else BASE_FOV + clampf((speed - 6.0) * 1.5, 0.0, 6.0)
	fov = lerpf(fov, wanted, minf(delta * 12.0, 1.0))
	# Поверженный вампир падает на землю.
	_dip = move_toward(_dip, 0.0, delta * 1.6)
	_eye = move_toward(
		_eye, FALLEN if fallen else _eye_level() - _dip, delta * 4.0 * maxf(height, 1.0)
	)
	position = Vector3.UP * _eye + _body.global_basis.inverse() * lag()
	_tilt = lerpf(_tilt, 0.7 if fallen else lean, minf(delta * 7.0, 1.0))
	_roll_speed += (-_roll * 220.0 - _roll_speed * 20.0) * minf(delta, 0.02)
	_roll += _roll_speed * minf(delta, 0.02)
	rotation.z = _tilt + _roll


func eyes() -> Vector3:
	return _body.global_position + Vector3.UP * _eye


func direction() -> Vector3:
	return -global_basis.z


## Откуда вылетают снаряды: левая ладонь.
func hand_position() -> Vector3:
	return eyes() + global_basis * HAND


## Великан не пробивает головой потолок.
func _eye_level() -> float:
	var wanted := EYES * height
	if height <= 1.0:
		return wanted
	var from := _body.global_position + Vector3.UP * EYES * 0.8
	var up := _body.global_position + Vector3.UP * (wanted + HEADROOM)
	var query := PhysicsRayQueryParameters3D.create(from, up, Layers.WORLD)
	var ceiling := get_world_3d().direct_space_state.intersect_ray(query)
	if ceiling.is_empty():
		return wanted
	return maxf(ceiling.position.y - HEADROOM - _body.global_position.y, EYES * 0.9)


## Откуда и куда летит снаряд: [точка, направление]. ahead: на сколько он больше ладони.
## Вплотную к стене или врагу ладонь уже за ними, поэтому снаряд выходит из глаз.
func launch_line(ahead: float) -> Array[Vector3]:
	var free := absf(HAND.z) + ahead
	if eyes().distance_to(aim_point(free)) < free - 0.01:
		return [eyes(), direction()]
	var hand := hand_position()
	var dir := (aim_point() - hand).normalized()
	return [hand + dir * ahead, dir]


## Точка в мире под прицелом.
func aim_point(reach := 80.0) -> Vector3:
	var from := eyes()
	var to := from + direction() * reach
	var mask := Layers.WORLD | Layers.ENEMIES
	var query := PhysicsRayQueryParameters3D.create(from, to, mask)
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	return to if hit.is_empty() else hit.position
