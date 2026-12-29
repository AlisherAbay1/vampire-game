class_name EnemyMover
extends Node
## Передвижение врага по улицам, стенам и воздуху. Куда идти, решают состояния,
## как именно туда добраться, зависит от EnemyData.travel.

const GRAVITY := 20.0
const REPATH_TIME := 0.3
## Издали дорога меняется мало.
const FAR_REPATH_TIME := 0.9
## С такой разницы высот цель считается стоящей на крыше.
const ROOF_HEIGHT := 2.5
const FLOAT_SPEED := 6.0
## С такого расстояния поворот пути считается пройденным.
const SMALL_STEP := 0.8
const BIG_STEP := 1.2
## Раз в столько секунд враг проверяет, не теснят ли его соседи.
const CROWD_TIME := 0.08
## Раз в столько секунд враг сверяется с дорогой: вблизи и издали.
const COURSE_TIME := 0.03
const FAR_COURSE_TIME := 0.08
const FAR := 14.0

## Скорость, которую просит текущее состояние. Сбрасывается каждый кадр.
var wanted := Vector3.ZERO
## Состояния, где летуна тянет к земле, выключают полёт.
var airborne := false

var _repath := randf() * REPATH_TIME
var _knockback := Vector3.ZERO
var _climbing := false
## Начало случайное, чтобы соседи пересчитывали давку в разные кадры.
var _crowd_left := randf() * CROWD_TIME
var _crowd_push := Vector3.ZERO
var _course_left := 0.0
var _course := Vector3.ZERO

@onready var _enemy: Enemy = owner
@onready var _agent: NavigationAgent3D = $"../Agent"


## Крупные твари ходят по своей карте, чтобы не застревать в щелях.
func setup(data: EnemyData) -> void:
	airborne = data.travel == EnemyData.Travel.AIR
	var big := data.is_big()
	var human_map := _enemy.get_world_3d().navigation_map
	_agent.set_navigation_map(_enemy.spawner.city.navigation.big_map if big else human_map)
	_agent.path_desired_distance = BIG_STEP if big else SMALL_STEP


func begin_frame() -> void:
	wanted = Vector3.ZERO
	_climbing = false


func finish_frame(delta: float) -> void:
	var move := wanted * _enemy.pace()
	_enemy.velocity.x = move.x + _knockback.x
	_enemy.velocity.z = move.z + _knockback.z
	if _is_flying():
		_enemy.velocity.y = move_toward(_enemy.velocity.y, move.y, 30.0 * delta)
	elif is_climbing():
		_enemy.velocity.y = _enemy.data.speed
	elif _enemy.is_on_floor() and _enemy.velocity.y <= 0.0:
		_enemy.velocity.y = 0.0
	else:
		_enemy.velocity.y -= GRAVITY * delta
	_knockback = _knockback.move_toward(Vector3.ZERO, 30.0 * delta)
	_slide(delta)


## Движок двигает тело ровно на один шаг физики. Пропустивший шаг проходит за раз два.
func _slide(delta: float) -> void:
	var steps := delta / _enemy.get_physics_process_delta_time()
	_enemy.velocity *= steps
	_enemy.move_and_slide()
	_enemy.velocity /= steps


## Чем крупнее тварь, тем труднее её сдвинуть.
func push(force: Vector3) -> void:
	var weight := maxf(_enemy.data.radius / 0.4, 1.0)
	_knockback = Vector3(force.x, 0, force.z) / weight
	_enemy.velocity.y = maxf(_enemy.velocity.y, force.y / weight)


## Бросок в сторону по собственной воле: вес тела ему не помеха.
func dash(force: Vector3) -> void:
	_knockback = Vector3(force.x, 0, force.z)


func approach(delta: float) -> void:
	var dir := Vector3.ZERO
	match _enemy.data.travel:
		EnemyData.Travel.AIR:
			dir = _air_direction()
		EnemyData.Travel.WALLS when _is_target_on_roof() or not _is_near_ground():
			dir = _enemy.senses.to_target().normalized()
			_climbing = true
		_:
			dir = _path_direction(delta)
	var flat := Vector3(dir.x, 0, dir.z)
	flat = (flat + _separation(delta)).limit_length(1.0)
	_enemy.face(flat, delta * 8.0)
	wanted = Vector3(flat.x, dir.y, flat.z) * _enemy.data.speed


## Целясь, летун держит высоту, а скалолаз не отпускает стену.
func hover() -> void:
	if _is_flying():
		wanted.y = _climb_rate()
	elif _enemy.data.travel == EnemyData.Travel.WALLS and _enemy.is_on_wall_only():
		_climbing = true
		wanted = _enemy.senses.to_target().normalized()


func is_climbing() -> bool:
	return _climbing and _enemy.is_on_wall()


func _is_flying() -> bool:
	return airborne and not _enemy.status.is_immobilized()


func _is_target_on_roof() -> bool:
	return _enemy.target.global_position.y - _enemy.global_position.y > ROOF_HEIGHT


func _is_near_ground() -> bool:
	return _enemy.global_position.y < ROOF_HEIGHT


func _path_direction(delta: float) -> Vector3:
	_repath -= delta
	_course_left -= delta
	var to := _enemy.senses.to_target()
	var is_far := to.length_squared() > FAR * FAR
	if _course and _course_left > 0.0:
		return _course
	_course_left = FAR_COURSE_TIME if is_far else COURSE_TIME
	if _repath <= 0.0:
		_repath = FAR_REPATH_TIME if is_far else REPATH_TIME
		_agent.target_position = _enemy.target.global_position
	var dir := _agent.get_next_path_position() - _enemy.global_position
	dir.y = 0.0
	_course = (to if dir.length() < 0.05 else dir).normalized()
	return _course


## Напрямик к цели, а если впереди стена, сперва вверх через крышу.
func _air_direction() -> Vector3:
	var dir := _enemy.senses.to_target().normalized()
	var from := _enemy.center()
	if not Targeting.is_clear(_enemy.get_world_3d(), from, from + dir * (3.0 + _enemy.data.radius)):
		return dir * 0.1 + Vector3.UP * 1.3
	return Vector3(dir.x, _climb_rate() / _enemy.data.speed, dir.z)


func _climb_rate() -> float:
	var height := _enemy.target.global_position.y + _enemy.data.flight_height
	return clampf((height - _enemy.global_position.y) * 3.0, -FLOAT_SPEED, FLOAT_SPEED)


## Чтобы толпа не слипалась в одну точку.
func _separation(delta: float) -> Vector3:
	_crowd_left -= delta
	if _crowd_left > 0.0:
		return _crowd_push
	_crowd_left = CROWD_TIME
	_crowd_push = Vector3.ZERO
	var here := _enemy.global_position
	var personal := 0.8 + _enemy.data.radius
	for other in Targeting.neighbours(get_tree(), here):
		var away := here - other.global_position
		away.y = 0.0
		var spacing := personal + other.data.radius
		var distance := away.length_squared()
		if distance < spacing * spacing and distance > 0.0001:
			distance = sqrt(distance)
			_crowd_push += away / distance * (spacing - distance) * 0.8
	return _crowd_push
