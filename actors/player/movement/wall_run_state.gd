class_name WallRunState
extends PlayerState
## Бег по стене. Если смотреть на стену, вампир взбегает вверх, если вдоль, бежит вбок.

const CLIMB_ANGLE := 0.62
const TILT := 0.2

var _normal := Vector3.ZERO
var _time := 0.0


static func find_wall(who: Player) -> Dictionary:
	var forward := who.look_forward()
	var right := who.global_basis.x
	for dir: Vector3 in [forward, right, -right, (forward + right) * 0.7, (forward - right) * 0.7]:
		var wall := who.motor.wall_towards(dir)
		if not wall.is_empty():
			return wall
	return {}


func enter(_params: Dictionary) -> void:
	_normal = find_wall(player).normal
	_time = 0.0


func exit() -> void:
	player.head.lean = 0.0


func physics_update(delta: float) -> void:
	_time += delta
	motor.wall_time_left -= delta
	var wall := motor.wall_towards(-_normal, 1.3)
	if Input.is_action_just_pressed(&"jump"):
		_jump_off()
	elif motor.wants_bat():
		motor.transition(&"Bat")
	elif wall.is_empty():
		_vault()
	elif motor.wall_time_left <= 0.0 or player.move_input().y > -0.3 or player.is_on_floor():
		motor.transition(&"Walk", {"wall_pause": WalkState.WALL_PAUSE})
	else:
		_normal = wall.normal
		_run()


func is_climbing() -> bool:
	return player.look_forward().dot(-_normal) > CLIMB_ANGLE


func _run() -> void:
	var speed := motor.speed_scale()
	if is_climbing():
		player.head.lean = 0.0
		player.velocity = Vector3.UP * motor.climb_speed * speed - _normal * 1.5
		return
	var along := _normal.cross(Vector3.UP)
	if along.dot(player.look_forward()) < 0.0:
		along = -along
	# Сначала чуть вверх, к концу начинает сползать.
	var lift := lerpf(3.5, -2.0, clampf(_time / 1.6, 0.0, 1.0))
	player.velocity = along * motor.wall_run_speed * speed + Vector3.UP * lift - _normal * 1.5
	player.head.lean = -signf(player.global_basis.x.dot(_normal)) * TILT


func _jump_off() -> void:
	var forward := player.look_forward()
	if is_climbing():
		forward = Vector3.ZERO
	player.velocity = _normal * 7.0 + forward * 6.0
	motor.jumps_left = maxi(motor.jumps_left, 1)
	motor.wall_time_left = maxf(motor.wall_time_left, motor.wall_time * 0.6)
	motor.jump(1.05)
	motor.transition(&"Walk", {"wall_pause": 0.3})


## Стена кончилась: перемахивает через край на крышу.
func _vault() -> void:
	if is_climbing():
		player.velocity = Vector3.UP * 6.5 - _normal * 6.0
	motor.transition(&"Walk", {"wall_pause": 0.35})
