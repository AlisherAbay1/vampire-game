class_name Enemy
extends CharacterBody3D
## Враг: идёт к вампиру по улицам, атакует, при малом здоровье слабеет.
## Ослабленного врага можно поглотить и получить его силу.

signal removed(enemy: Enemy, absorbed: bool)

enum State { CHASE, WINDUP, WEAKENED, ABSORBED, DEAD }

const TYPES := {
	&"thug": {
		"power": &"", "health": 50.0, "speed": 4.2, "damage": 8.0, "range": 1.9,
		"windup": 0.45, "cooldown": 1.2, "bulk": 1.0, "scale": 1.0,
		"cloth": Color(0.32, 0.3, 0.34),
	},
	&"pyro": {
		"power": Powers.FIRE, "health": 60.0, "speed": 3.6, "damage": 12.0, "range": 13.0,
		"windup": 0.7, "cooldown": 2.2, "bulk": 0.95, "scale": 1.0,
		"cloth": Color(0.5, 0.16, 0.05),
	},
	&"runner": {
		"power": Powers.DASH, "health": 45.0, "speed": 7.8, "damage": 7.0, "range": 1.9,
		"windup": 0.25, "cooldown": 0.9, "bulk": 0.8, "scale": 0.95,
		"cloth": Color(0.05, 0.25, 0.42),
	},
	&"brute": {
		"power": Powers.SLAM, "health": 140.0, "speed": 3.0, "damage": 20.0, "range": 2.7,
		"windup": 0.8, "cooldown": 2.0, "bulk": 1.5, "scale": 1.35,
		"cloth": Color(0.14, 0.32, 0.12),
	},
}

const GRAVITY := 20.0
const WEAK_SHARE := 0.3
const WEAK_TIME := 6.0

@export var type: StringName = &"thug"

var stats: Dictionary
var power: StringName = &""
var health := 1.0
var state := State.CHASE
var target: Player

var _timer := 0.0
var _cooldown := 0.0
var _repath := 0.0
var _knockback := Vector3.ZERO

@onready var model: Humanoid = $Model
@onready var agent: NavigationAgent3D = $Agent
@onready var hint: Label3D = $Hint


func _ready() -> void:
	stats = TYPES[type]
	power = stats.power
	health = stats.health
	model.build(stats.cloth, Color(0.72, 0.55, 0.45), power_color(), stats.bulk)
	model.scale = Vector3.ONE * stats.scale
	hint.position.y = 2.4 * stats.scale
	hint.modulate = power_color()
	hint.visible = false
	_repath = randf() * 0.3
	_cooldown = randf_range(0.3, 1.0)
	target = get_tree().get_first_node_in_group("player")


func power_color() -> Color:
	return Color(0.9, 0.08, 0.12) if power == &"" else Powers.DATA[power].color


func can_be_absorbed() -> bool:
	return state == State.WEAKENED


func _physics_process(delta: float) -> void:
	_timer -= delta
	_cooldown -= delta
	var move := Vector3.ZERO
	match state:
		State.CHASE:
			move = _chase(delta)
		State.WINDUP:
			_face(_to_target(), delta * 6.0)
			if _timer <= 0.0:
				_strike()
		State.WEAKENED:
			if _timer <= 0.0:
				_recover()
	velocity.x = move.x + _knockback.x
	velocity.z = move.z + _knockback.z
	velocity.y = 0.0 if is_on_floor() and velocity.y <= 0.0 else velocity.y - GRAVITY * delta
	_knockback = _knockback.move_toward(Vector3.ZERO, 30.0 * delta)
	move_and_slide()
	model.animate(move.length(), delta)


func _to_target() -> Vector3:
	var to := target.global_position - global_position
	to.y = 0.0
	return to


func _chase(delta: float) -> Vector3:
	if target == null or target.is_dead:
		return Vector3.ZERO
	var to := _to_target()
	if to.length() <= stats.range and _sees_target():
		_face(to, delta * 10.0)
		if _cooldown <= 0.0:
			state = State.WINDUP
			_timer = stats.windup
			model.attack()
		return Vector3.ZERO
	_repath -= delta
	if _repath <= 0.0:
		_repath = 0.3
		agent.target_position = target.global_position
	var dir := agent.get_next_path_position() - global_position
	dir.y = 0.0
	if dir.length() < 0.05:
		dir = to
	dir = (dir.normalized() + _separation()).normalized()
	_face(dir, delta * 8.0)
	return dir * stats.speed


## Чтобы толпа не слипалась в одну точку.
func _separation() -> Vector3:
	var push := Vector3.ZERO
	for other: Enemy in get_tree().get_nodes_in_group("enemies"):
		var away := global_position - other.global_position
		away.y = 0.0
		var distance := away.length()
		if other != self and distance < 1.6 and distance > 0.01:
			push += away / distance * (1.6 - distance)
	return push * 0.8


func _sees_target() -> bool:
	var query := PhysicsRayQueryParameters3D.create(
		global_position + Vector3.UP * 1.4, target.global_position + Vector3.UP * 1.2, 1)
	return get_world_3d().direct_space_state.intersect_ray(query).is_empty()


func _strike() -> void:
	state = State.CHASE
	_cooldown = stats.cooldown
	if target.is_dead:
		return
	if type == &"pyro":
		var from := global_position + Vector3.UP * 1.4
		var aim := target.global_position + Vector3.UP * 1.1 - from
		Projectile.launch(get_parent(), from + aim.normalized() * 0.6, aim, 13.0, stats.damage, 0.0, false)
		return
	if type == &"brute":
		Fx.shockwave(get_parent(), global_position, power_color(), stats.range)
	# Успел отойти во время замаха, значит увернулся.
	if global_position.distance_to(target.global_position) <= stats.range + 0.4:
		target.take_damage(stats.damage)


func take_damage(amount: float, push := Vector3.ZERO) -> void:
	if state == State.DEAD or state == State.ABSORBED:
		return
	model.flash()
	Fx.splash(get_parent(), global_position + Vector3.UP * 1.2, Color(0.7, 0.0, 0.03))
	_knockback = Vector3(push.x, 0, push.z)
	velocity.y = maxf(velocity.y, push.y)
	var was_weak := state == State.WEAKENED
	health -= amount
	if was_weak:
		if health <= 0.0:
			_die()
		return
	if health <= stats.health * WEAK_SHARE:
		# Первый раз враг не умирает, а слабеет: у игрока всегда есть шанс поглотить.
		health = maxf(health, 1.0)
		state = State.WEAKENED
		_timer = WEAK_TIME
		model.kneeling = true
		hint.visible = true


func _recover() -> void:
	state = State.CHASE
	health = stats.health * 0.5
	model.kneeling = false
	hint.visible = false


func start_being_absorbed() -> void:
	state = State.ABSORBED
	hint.visible = false


func finish_absorbed() -> void:
	Fx.burst(get_parent(), global_position + Vector3.UP, power_color(), 1.6)
	removed.emit(self, true)
	queue_free()


func _die() -> void:
	state = State.DEAD
	removed.emit(self, false)
	remove_from_group("enemies")
	hint.visible = false
	collision_layer = 0
	var tween := create_tween().set_parallel()
	tween.tween_property(model, "scale", Vector3.ONE * 0.05, 0.35)
	tween.chain().tween_callback(queue_free)


func _face(dir: Vector3, weight: float) -> void:
	if dir.length() > 0.05:
		model.rotation.y = lerp_angle(model.rotation.y, atan2(-dir.x, -dir.z), clampf(weight, 0.0, 1.0))
