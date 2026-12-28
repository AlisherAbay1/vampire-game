class_name WalkState
extends PlayerState
## Ходьба, бег, прыжки и полёт по инерции.

## Прыжок ещё сработает, если шагнуть с края чуть раньше.
const COYOTE_TIME := 0.12
## А нажатый чуть раньше приземления сработает, когда ноги коснутся земли.
const JUMP_MEMORY := 0.12
const WALL_PAUSE := 0.2

var _air_time := 0.0
var _wall_pause := 0.0
var _fall_speed := 0.0
var _jump_wish := 0.0


## params.wall_pause: сколько не цепляться за стены, например после прыжка от стены.
func enter(params: Dictionary) -> void:
	_air_time = COYOTE_TIME
	_wall_pause = params.get("wall_pause", 0.0)
	_jump_wish = 0.0


func physics_update(delta: float) -> void:
	_wall_pause -= delta
	_track_ground(delta)
	_drop(delta)
	_move(delta)
	_jump_wish -= delta
	if Input.is_action_just_pressed(&"jump"):
		_jump_wish = JUMP_MEMORY
	if _jump_wish > 0.0 and _try_jump():
		_jump_wish = 0.0
	if motor.wants_bat():
		motor.transition(&"Bat")
	elif _wants_wall():
		motor.transition(&"WallRun")


func _track_ground(delta: float) -> void:
	if player.is_on_floor():
		if _fall_speed > 1.0:
			motor.landed.emit(_fall_speed)
		_fall_speed = 0.0
		_air_time = 0.0
		motor.refresh_air()
	else:
		_air_time += delta
		_fall_speed = maxf(-player.velocity.y, 0.0)


## Крылья держат в воздухе, без них вампир просто падает.
func _drop(delta: float) -> void:
	if not player.body.has_wings():
		motor.fall(delta)
		return
	var rising := Input.is_action_pressed(&"jump") and _air_time > 0.25
	if not rising:
		motor.fall(delta, PlayerBody.GLIDE_SHARE if player.velocity.y < 0.0 else 1.0)
	player.body.glide(rising, delta)


func _move(delta: float) -> void:
	var grounded := player.is_on_floor()
	var dir := motor.world_direction(player.move_input())
	var speed := motor.sprint_speed if Input.is_action_pressed(&"sprint") else motor.walk_speed
	var control := (60.0 if grounded else 25.0) * delta
	var wanted := dir * speed * motor.speed_scale()
	player.velocity.x = move_toward(player.velocity.x, wanted.x, control)
	player.velocity.z = move_toward(player.velocity.z, wanted.z, control)


func _try_jump() -> bool:
	if player.is_on_floor() or _air_time < COYOTE_TIME:
		_air_time = COYOTE_TIME
		motor.jump()
	elif motor.jumps_left > 0:
		motor.jumps_left -= 1
		motor.jump()
		Fx.shockwave(player.get_parent(), player.global_position, Color(0.8, 0.1, 0.2), 1.4)
	else:
		return false
	return true


## Вампир цепляется за стену, если прижимается к ней в воздухе.
func _wants_wall() -> bool:
	if player.is_on_floor() or _air_time < 0.08 or _wall_pause > 0.0:
		return false
	if motor.wall_time_left <= 0.0 or player.move_input().y > -0.3:
		return false
	return not WallRunState.find_wall(player).is_empty()
