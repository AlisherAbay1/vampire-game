class_name Enemy
extends CharacterBody3D
## Враг: идёт к вампиру по улицам, атакует, при малом здоровье слабеет.
## Ослабленного врага можно поглотить и получить его силу.

signal removed(enemy: Enemy, absorbed: bool)

enum State { CHASE, WINDUP, LEAP, WEAKENED, ABSORBED, DEAD, TRANSFORM }

## unlock: после скольких побеждённых врагов тип начинает появляться.
## body: рост и радиус в метрах.
const TYPES := {
	&"thug": {
		"model": "thug", "power": &"", "health": 50.0, "speed": 4.2, "damage": 8.0, "range": 2.0,
		"windup": 0.45, "cooldown": 1.2, "attack": &"swing", "body": Vector2(1.9, 0.4), "unlock": 0,
	},
	&"pyro": {
		"model": "pyro", "power": Powers.FIRE, "health": 60.0, "speed": 3.6, "damage": 12.0, "range": 13.0,
		"windup": 0.7, "cooldown": 2.2, "attack": &"cast", "body": Vector2(1.95, 0.4), "unlock": 0,
	},
	&"runner": {
		"model": "runner", "power": Powers.DASH, "health": 45.0, "speed": 7.8, "damage": 7.0, "range": 2.0,
		"windup": 0.28, "cooldown": 0.9, "attack": &"claws", "body": Vector2(1.7, 0.4), "unlock": 0,
	},
	&"brute": {
		"model": "brute", "power": Powers.SLAM, "health": 140.0, "speed": 3.0, "damage": 20.0, "range": 3.0,
		"windup": 0.8, "cooldown": 2.0, "attack": &"slam", "body": Vector2(2.5, 0.65), "unlock": 0,
	},
	&"knight": {
		"model": "knight", "power": Powers.SWORD, "health": 230.0, "speed": 3.8, "damage": 24.0, "range": 3.8,
		"windup": 0.65, "cooldown": 1.7, "attack": &"swing", "body": Vector2(2.9, 0.7), "unlock": 6,
	},
	&"storm": {
		"model": "storm", "power": Powers.LIGHTNING, "health": 150.0, "speed": 4.4, "damage": 20.0, "range": 17.0,
		"windup": 0.6, "cooldown": 2.4, "attack": &"cast", "body": Vector2(2.9, 0.6), "unlock": 12,
	},
	&"golem": {
		"model": "golem", "power": Powers.FROST, "health": 380.0, "speed": 2.6, "damage": 28.0, "range": 11.0,
		"windup": 0.95, "cooldown": 2.3, "attack": &"slam", "body": Vector2(3.6, 1.1), "unlock": 18,
	},
	&"beast": {
		"model": "beast", "power": &"", "health": 300.0, "speed": 6.4, "damage": 22.0, "range": 3.4,
		"windup": 0.4, "cooldown": 1.3, "attack": &"claws", "body": Vector2(3.0, 0.9), "unlock": 24, "max_health": 10.0,
	},
}

const GRAVITY := 20.0
const WEAK_SHARE := 0.3
const WEAK_TIME := 6.0
const LEAP_TIME := 0.9
const LEAP_RADIUS := 3.6
## Крупные твари ходят по отдельной карте с широкими проходами.
const BIG_RADIUS := 0.6

@export var type: StringName = &"thug"
## Множитель здоровья: растёт по ходу игры.
var toughness := 1.0

var stats: Dictionary
var power: StringName = &""
var health := 1.0
var max_health := 1.0
var state := State.CHASE
var target: Player

var _timer := 0.0
var _cooldown := 0.0
var _repath := 0.0
var _frozen := 0.0
var _burning := 0.0
var _burn_damage := 0.0
var _burn_tick := 0.0
var _knockback := Vector3.ZERO
var _leap := Vector3.ZERO
var _attack: StringName = &""

@onready var model: MonsterModel = $Model
@onready var agent: NavigationAgent3D = $Agent
@onready var hint: Label3D = $Hint
@onready var collision: CollisionShape3D = $Collision


func _ready() -> void:
	target = get_tree().get_first_node_in_group("player")
	hint.visible = false
	_repath = randf() * 0.3
	_cooldown = randf_range(0.3, 1.0)
	_apply_stats(TYPES[type])
	model.hover = type == &"storm"


func _apply_stats(new_stats: Dictionary) -> void:
	stats = new_stats
	power = stats.power
	max_health = stats.health * toughness
	health = max_health
	var body: Vector2 = stats.body
	model.setup(stats.model, body.x / 1.85)
	var shape := CapsuleShape3D.new()
	shape.height = body.x
	shape.radius = body.y
	collision.shape = shape
	collision.position.y = body.x * 0.5
	hint.position.y = body.x + 0.6
	hint.modulate = power_color()
	if body.y >= BIG_RADIUS:
		var city: City = get_tree().get_first_node_in_group("city")
		agent.set_navigation_map(city.big_map)
		agent.path_desired_distance = 1.2


func radius() -> float:
	return stats.body.y


func center() -> Vector3:
	return global_position + Vector3.UP * stats.body.x * 0.55


func power_color() -> Color:
	return Color(0.9, 0.08, 0.12) if power == &"" else Powers.DATA[power].color


func can_be_absorbed() -> bool:
	return state == State.WEAKENED


func is_alive() -> bool:
	return state != State.DEAD and state != State.ABSORBED


func _physics_process(delta: float) -> void:
	_process_burning(delta)
	var move := Vector3.ZERO
	if _frozen > 0.0:
		_frozen -= delta
		if _frozen <= 0.0:
			model.set_frozen(false)
	else:
		_timer -= delta
		_cooldown -= delta
		move = _think(delta)
	velocity.x = move.x + _knockback.x
	velocity.z = move.z + _knockback.z
	if is_on_floor() and velocity.y <= 0.0:
		velocity.y = 0.0
	else:
		velocity.y -= GRAVITY * delta
	_knockback = _knockback.move_toward(Vector3.ZERO, 30.0 * delta)
	move_and_slide()
	model.animate(move.length(), delta)


## Решает, что делать, и возвращает желаемую скорость.
func _think(delta: float) -> Vector3:
	match state:
		State.CHASE:
			return _chase(delta)
		State.WINDUP:
			_face(_to_target(), delta * 4.0)
			if _timer <= 0.0:
				state = State.CHASE
				_cooldown = stats.cooldown
				if not target.is_dead:
					_strike(_attack)
		State.LEAP:
			if _timer <= 0.0:
				_land()
			return _leap
		State.WEAKENED:
			if _timer <= 0.0:
				_recover()
	return Vector3.ZERO


func _to_target() -> Vector3:
	var to := target.global_position - global_position
	to.y = 0.0
	return to


func _chase(delta: float) -> Vector3:
	if target == null or target.is_dead:
		return Vector3.ZERO
	var to := _to_target()
	var choice := _choose_attack(to.length())
	if choice != &"" and _sees_target():
		_face(to, delta * 10.0)
		if _cooldown <= 0.0:
			_begin(choice)
		return Vector3.ZERO
	return _walk_to_target(to, delta)


func _walk_to_target(to: Vector3, delta: float) -> Vector3:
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


## Какой атакой достаём с такого расстояния. Пустая строка: надо подойти.
func _choose_attack(distance: float) -> StringName:
	if type == &"beast" and distance > 6.0 and distance < 14.0 and _cooldown <= 0.0:
		return &"leap"
	return stats.attack if distance <= stats.range else &""


func _begin(attack: StringName) -> void:
	_attack = attack
	state = State.WINDUP
	_timer = stats.windup
	model.attack(&"slam" if attack == &"leap" else attack, stats.windup)
	if type == &"storm":
		Hazard.warn(get_parent(), target.global_position, 2.4, stats.windup + 0.45, stats.damage, power_color(), true)


## Чтобы толпа не слипалась в одну точку.
func _separation() -> Vector3:
	var push := Vector3.ZERO
	for other: Enemy in get_tree().get_nodes_in_group("enemies"):
		var away := global_position - other.global_position
		away.y = 0.0
		var distance := away.length()
		var wanted := 0.8 + radius() + other.radius()
		if other != self and distance < wanted and distance > 0.01:
			push += away / distance * (wanted - distance)
	return push * 0.8


func _sees_target() -> bool:
	var query := PhysicsRayQueryParameters3D.create(
		global_position + Vector3.UP * 1.4, target.global_position + Vector3.UP * 1.2, 1)
	return get_world_3d().direct_space_state.intersect_ray(query).is_empty()


func _strike(attack: StringName) -> void:
	if attack == &"leap":
		_jump(target.global_position)
		return
	match type:
		&"pyro":
			_shoot(target.global_position + Vector3.UP * 1.2, 13.0, stats.damage, power_color())
			return
		&"storm":
			return
		&"golem":
			_strike_golem()
			return
		&"brute":
			Fx.shockwave(get_parent(), global_position, power_color(), stats.range)
	_hit_near(stats.range + 0.5, stats.damage)


## Вблизи голем бьёт кулаками, издалека бросает осколки льда.
func _strike_golem() -> void:
	Fx.shockwave(get_parent(), global_position, power_color(), 4.0)
	if _to_target().length() <= 4.2:
		_hit_near(4.2, stats.damage)
		return
	var aim := target.global_position + Vector3.UP * 1.1
	var side := _to_target().normalized().cross(Vector3.UP)
	for i in [-1, 0, 1]:
		_shoot(aim + side * i * 1.8, 15.0, 10.0, power_color(), 2.0)


## Если игрок успел отойти во время замаха, он увернулся.
func _hit_near(reach: float, damage: float) -> void:
	if global_position.distance_to(target.global_position) <= reach:
		target.take_damage(damage, global_position)


func _shoot(at: Vector3, speed: float, damage: float, color: Color, slow := 0.0) -> void:
	var from: Vector3 = global_position + Vector3.UP * stats.body.x * 0.62
	var dir: Vector3 = (at - from).normalized()
	Projectile.launch(get_parent(), from + dir * (radius() + 0.3), dir, speed, damage, 0.0, false, color, slow)


func _jump(at: Vector3) -> void:
	var to := at - global_position
	to.y = 0.0
	state = State.LEAP
	_timer = LEAP_TIME
	_leap = to / LEAP_TIME
	velocity.y = GRAVITY * LEAP_TIME * 0.5
	Hazard.warn(get_parent(), at, _leap_radius(), LEAP_TIME, 0.0, Color(1.0, 0.25, 0.1))


func _leap_radius() -> float:
	return LEAP_RADIUS


func _land() -> void:
	state = State.CHASE
	_cooldown = stats.cooldown
	Fx.shockwave(get_parent(), global_position, Color(1.0, 0.3, 0.1), _leap_radius())
	_hit_near(_leap_radius(), stats.damage)


# --- Получение урона ---

func take_damage(amount: float, push := Vector3.ZERO) -> void:
	if not is_alive() or state == State.TRANSFORM:
		return
	model.flash()
	Fx.splash(get_parent(), center(), Color(0.7, 0.0, 0.03))
	# Чем крупнее тварь, тем труднее её сдвинуть.
	var weight := maxf(radius() / 0.4, 1.0)
	_knockback = Vector3(push.x, 0, push.z) / weight
	velocity.y = maxf(velocity.y, push.y / weight)
	health -= amount
	if state == State.WEAKENED:
		if health <= 0.0:
			_die()
	elif health <= _weak_limit():
		_weaken()


func _weak_limit() -> float:
	return max_health * WEAK_SHARE


## Первый раз враг не умирает, а слабеет: у игрока всегда есть шанс поглотить.
func _weaken() -> void:
	health = maxf(health, 1.0)
	state = State.WEAKENED
	_timer = WEAK_TIME
	model.kneeling = true
	hint.visible = true


func _recover() -> void:
	state = State.CHASE
	health = max_health * 0.5
	model.kneeling = false
	hint.visible = false


func freeze(seconds: float) -> void:
	if is_alive():
		_frozen = maxf(_frozen, seconds)
		model.set_frozen(true)


func ignite(damage_per_second: float, seconds: float) -> void:
	_burning = seconds
	_burn_damage = damage_per_second


func _process_burning(delta: float) -> void:
	if _burning <= 0.0 or state == State.WEAKENED:
		return
	_burning -= delta
	_burn_tick -= delta
	if _burn_tick <= 0.0:
		_burn_tick = 0.5
		Fx.burst(get_parent(), center(), Powers.DATA[Powers.SWORD].color, radius() + 0.4, 0.3)
		take_damage(_burn_damage * 0.5)


# --- Поглощение и смерть ---

func start_being_absorbed() -> void:
	state = State.ABSORBED
	hint.visible = false


func finish_absorbed() -> void:
	Fx.burst(get_parent(), center(), power_color(), 1.6 + radius())
	removed.emit(self, true)
	remove_from_group("enemies")
	queue_free()


func _die() -> void:
	state = State.DEAD
	removed.emit(self, false)
	remove_from_group("enemies")
	hint.visible = false
	collision_layer = 0
	collision_mask = 1
	model.kneeling = false
	model.fall(0.5).tween_callback(queue_free)


func _face(dir: Vector3, weight: float) -> void:
	if dir.length() > 0.05:
		model.rotation.y = lerp_angle(model.rotation.y, atan2(-dir.x, -dir.z), clampf(weight, 0.0, 1.0))
