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
## Такую тесноту стоящий терпит, доля полной скорости.
const NUDGE := 0.4
const FAR_COURSE_TIME := 0.08
const FAR := 14.0
## На сколько метров летун смотрит вперёд и вверх.
const LOOKOUT := 3.0
const HEADROOM := 0.6
## Столько секунд летун держится дороги, когда упёрся головой, и дольше этого не станет.
const DETOUR_TIME := 3.0
const LONGEST_DETOUR := 12.0
## На ступеньку такой высоты пеший поднимается на ходу, подпрыгивая с такой скоростью.
const STAIR := 0.5
const STAIR_HOP := 4.6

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
var _detour_left := 0.0
## С каждой неудачей крюк длиннее: короткого не хватило, чтобы обойти этот дом.
var _detour_time := DETOUR_TIME

@onready var _enemy: Enemy = owner
@onready var _agent: NavigationAgent3D = $"../Agent"


## Крупные твари и великаны ходят по своим картам, чтобы не застревать в щелях и под карнизами.
func setup(data: EnemyData) -> void:
	airborne = data.travel == EnemyData.Travel.AIR
	_agent.set_navigation_map(_enemy.spawner.city.navigation.map_for(data))
	_agent.path_desired_distance = BIG_STEP if data.is_big() else SMALL_STEP
	# Дорога лежит на земле, а летун над ней: до поворота он иначе никогда бы не долетел.
	_agent.path_height_offset = -data.flight_height if airborne else 0.0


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
		_enemy.velocity.y = STAIR_HOP if _is_at_stair() else 0.0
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
	if _enemy.data.is_rooted():
		return
	var weight := maxf(_enemy.data.radius / 0.4, 1.0)
	_knockback = Vector3(force.x, 0, force.z) / weight
	_enemy.velocity.y = maxf(_enemy.velocity.y, force.y / weight)


## Бросок в сторону по собственной воле: вес тела ему не помеха.
func dash(force: Vector3) -> void:
	_knockback = Vector3(force.x, 0, force.z)


## К самой жертве: по улицам, по воздуху, а на крышу и по стене.
func approach(delta: float) -> void:
	if (
		_enemy.data.travel == EnemyData.Travel.WALLS
		and (_is_target_on_roof() or not is_near_ground())
	):
		_climbing = true
		_go(_enemy.senses.to_target().normalized(), delta)
	else:
		travel(_enemy.target.global_position, delta)


## В любое место на улицах: в обход или наперерез.
func travel(goal: Vector3, delta: float) -> void:
	_go(_air_direction(goal, delta) if airborne else _path_direction(goal, delta), delta)


## Шаг без поиска дороги, вблизи от жертвы. way не длиннее единицы. Куда смотреть, решает
## тот, кто шагает.
func step(way: Vector3, haste: float, delta: float) -> void:
	hover()
	if _climbing:
		return
	var flat := way * haste
	if not _enemy.is_on_wall():
		var crush := _separation(delta)
		# Стоящего лёгкая теснота не шевелит, иначе толпа мелко дрожала бы.
		if flat != Vector3.ZERO or crush.length_squared() > NUDGE * NUDGE:
			flat = (flat + crush).limit_length(maxf(haste, 1.0))
	wanted.x = flat.x * _enemy.data.speed
	wanted.z = flat.z * _enemy.data.speed


func _go(dir: Vector3, delta: float) -> void:
	var flat := Vector3(dir.x, 0, dir.z)
	# В узком проходе двое распирали бы друг друга и застряли оба.
	if not _enemy.is_on_wall():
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


func is_near_ground() -> bool:
	return _enemy.global_position.y < ROOF_HEIGHT


func _path_direction(goal: Vector3, delta: float) -> Vector3:
	_repath -= delta
	_course_left -= delta
	var to := goal - _enemy.global_position
	to.y = 0.0
	var is_far := to.length_squared() > FAR * FAR
	if _course and _course_left > 0.0:
		return _course
	_course_left = FAR_COURSE_TIME if is_far else COURSE_TIME
	if _repath <= 0.0:
		_repath = FAR_REPATH_TIME if is_far else REPATH_TIME
		_agent.target_position = goal
	var dir := _agent.get_next_path_position() - _enemy.global_position
	dir.y = 0.0
	_course = (to if dir.length() < 0.05 else dir).normalized()
	return _course


## Напрямик к цели, а если впереди стена, сперва вверх через крышу. Упёрся головой в карниз,
## и тогда низом, по дороге.
func _air_direction(goal: Vector3, delta: float) -> Vector3:
	_detour_left -= delta
	if _detour_left > 0.0:
		var way := _path_direction(goal, delta)
		return Vector3(way.x, _climb_rate() / _enemy.data.speed, way.z)
	_course_left -= delta
	if _course_left > 0.0:
		return _course
	_course_left = FAR_COURSE_TIME
	var to := goal - _enemy.global_position
	to.y = 0.0
	var dir := to.normalized()
	if not _is_blocked(to.limit_length(LOOKOUT)):
		_course = Vector3(dir.x, _climb_rate() / _enemy.data.speed, dir.z)
	elif not _is_blocked(Vector3.UP * HEADROOM):
		_course = dir * 0.1 + Vector3.UP * 1.3
	else:
		_detour_left = _detour_time
		_detour_time = minf(_detour_time * 2.0, LONGEST_DETOUR)
	return _course


## Упрётся ли во что-нибудь тело, если сдвинется на столько. Луча из середины мало: он не видит
## ни угла, который заденет плечо, ни карниза под ногами.
func _is_blocked(motion: Vector3, rise := 0.1) -> bool:
	return _enemy.test_move(_enemy.global_transform.translated(Vector3.UP * rise), motion)


## Дорога идёт дальше, а ноги упёрлись в ступеньку: круглое тело само на неё не въедет.
func _is_at_stair() -> bool:
	if not _enemy.is_on_wall() or wanted == Vector3.ZERO:
		return false
	var step := Vector3(wanted.x, 0, wanted.z).normalized() * 0.3
	return _is_blocked(step, 0.02) and not _is_blocked(step, STAIR)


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
