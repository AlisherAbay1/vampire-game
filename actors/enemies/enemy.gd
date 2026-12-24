class_name Enemy
extends CharacterBody3D
## Враг. Решения принимают состояния (States), удары описаны в EnemyData,
## здесь только тело: движение, получение урона и то, чем пользуются состояния.

const GRAVITY := 20.0
const REPATH_TIME := 0.3
## При такой доле здоровья враг слабеет и его можно поглотить.
const WEAK_SHARE := 0.3

@export var data: EnemyData

## Множитель здоровья: растёт по ходу игры.
var toughness := 1.0
var target: Player
var attack_cooldown := 0.0
## Скорость, которую просит текущее состояние. Сбрасывается каждый кадр.
var move_velocity := Vector3.ZERO

var _repath := randf() * REPATH_TIME
var _knockback := Vector3.ZERO

@onready var health: HealthComponent = $Health
@onready var status: StatusComponent = $Status
@onready var states: StateMachine = $States
@onready var model: MonsterModel = $Model
@onready var hint: Label3D = $Hint
@onready var _agent: NavigationAgent3D = $Agent
@onready var _collision: CollisionShape3D = $Collision


func _ready() -> void:
	target = get_tree().get_first_node_in_group(&"player")
	attack_cooldown = randf_range(0.3, 1.0)
	hint.visible = false
	status.changed.connect(func() -> void: model.set_frozen(status.is_immobilized()))
	status.ticked.connect(_on_status_tick)
	apply_data(data)
	states.start()


func _physics_process(delta: float) -> void:
	move_velocity = Vector3.ZERO
	attack_cooldown -= delta
	if not status.is_immobilized():
		states.physics_update(delta)
	var move := move_velocity * status.speed_scale()
	velocity.x = move.x + _knockback.x
	velocity.z = move.z + _knockback.z
	if is_on_floor() and velocity.y <= 0.0:
		velocity.y = 0.0
	else:
		velocity.y -= GRAVITY * delta
	_knockback = _knockback.move_toward(Vector3.ZERO, 30.0 * delta)
	move_and_slide()
	model.animate(move.length(), delta)


## Принимает облик и характеристики. Босс вызывает это на каждой стадии.
func apply_data(new_data: EnemyData) -> void:
	data = new_data
	health.setup(data.health * toughness)
	model.setup(data)
	var shape := CapsuleShape3D.new()
	shape.height = data.height
	shape.radius = data.radius
	_collision.shape = shape
	_collision.position.y = data.height * 0.5
	hint.position.y = data.height + 0.6
	hint.modulate = data.color
	if data.is_big():
		var city: City = get_tree().get_first_node_in_group(&"city")
		_agent.set_navigation_map(city.navigation.big_map)
		_agent.path_desired_distance = 1.2


# --- Сведения о себе и цели ---


func center() -> Vector3:
	return global_position + Vector3.UP * data.height * 0.55


## Расстояние от точки до края врага.
func gap_to(point: Vector3) -> float:
	var foot := global_position
	foot.y = clampf(point.y, foot.y, foot.y + data.height)
	return foot.distance_to(point) - data.radius


func to_target() -> Vector3:
	var to := target.global_position - global_position
	to.y = 0.0
	return to


func sees_target() -> bool:
	var from := global_position + Vector3.UP * 1.4
	return Targeting.is_clear(get_world_3d(), from, target.global_position + Vector3.UP * 1.2)


func is_alive() -> bool:
	return not (states.is_in(&"Dead") or states.is_in(&"Absorbed"))


func can_be_absorbed() -> bool:
	return states.is_in(&"Weakened")


# --- Движение и выбор атаки ---


func face(dir: Vector3, weight: float) -> void:
	if dir.length() > 0.05:
		var angle := atan2(-dir.x, -dir.z)
		model.rotation.y = lerp_angle(model.rotation.y, angle, clampf(weight, 0.0, 1.0))


func approach_target(delta: float) -> void:
	_repath -= delta
	if _repath <= 0.0:
		_repath = REPATH_TIME
		_agent.target_position = target.global_position
	var dir := _agent.get_next_path_position() - global_position
	dir.y = 0.0
	if dir.length() < 0.05:
		dir = to_target()
	dir = (dir.normalized() + _separation()).normalized()
	face(dir, delta * 8.0)
	move_velocity = dir * data.speed


func in_attack_range(distance: float) -> bool:
	return data.attacks.any(func(attack: EnemyAttack) -> bool: return _available(attack, distance))


## Случайная из подходящих атак с учётом их веса.
func pick_attack(distance: float) -> EnemyAttack:
	var fitting := data.attacks.filter(
		func(attack: EnemyAttack) -> bool: return attack.fits(distance)
	)
	var weights := PackedFloat32Array()
	for attack: EnemyAttack in fitting:
		weights.append(attack.weight)
	return fitting[RandomNumberGenerator.new().rand_weighted(weights)]


## Дальние приёмы с минимальной дистанцией не повод стоять и ждать перезарядки.
func _available(attack: EnemyAttack, distance: float) -> bool:
	return attack.fits(distance) and (attack_cooldown <= 0.0 or attack.min_distance <= 0.0)


## Чтобы толпа не слипалась в одну точку.
func _separation() -> Vector3:
	var push := Vector3.ZERO
	for other in Targeting.all(get_tree()):
		var away := global_position - other.global_position
		away.y = 0.0
		var distance := away.length()
		var wanted := 0.8 + data.radius + other.data.radius
		if other != self and distance < wanted and distance > 0.01:
			push += away / distance * (wanted - distance)
	return push * 0.8


# --- Получение урона ---


func take_hit(hit: Hit) -> void:
	if not is_vulnerable():
		return
	for effect in hit.statuses:
		status.apply(effect, hit.amount)
	# Чем крупнее тварь, тем труднее её сдвинуть.
	var weight := maxf(data.radius / 0.4, 1.0)
	_knockback = Vector3(hit.push.x, 0, hit.push.z) / weight
	velocity.y = maxf(velocity.y, hit.push.y / weight)
	Fx.splash(get_parent(), center(), Color(0.7, 0.0, 0.03))
	_lose_health(hit.amount)


func _split() -> void:
	if data.split_into == null:
		return
	var spawner: EnemySpawner = get_tree().get_first_node_in_group(&"spawner")
	for i in data.split_count:
		var side := Vector3.RIGHT.rotated(Vector3.UP, TAU * i / data.split_count)
		spawner.spawn.call_deferred(data.split_into, global_position + side * data.radius)


func is_vulnerable() -> bool:
	return is_alive()


func _lose_health(amount: float) -> void:
	model.flash()
	if can_be_absorbed():
		health.damage(amount)
		if health.current <= 0.0:
			_defeat(false)
			_split()
			states.transition(&"Dead")
	elif health.current - amount <= health.maximum * _weak_share():
		# Первый раз враг не умирает, а слабеет: всегда есть шанс поглотить.
		health.restore(maxf(health.current - amount, 1.0))
		_on_exhausted()
	else:
		health.damage(amount)


func _weak_share() -> float:
	return WEAK_SHARE


func _on_exhausted() -> void:
	states.transition(&"Weakened")


func _on_status_tick(damage: float, color: Color) -> void:
	if is_vulnerable() and not can_be_absorbed():
		Fx.burst(get_parent(), center(), color, data.radius + 0.4, 0.3)
		_lose_health(damage)


# --- Поглощение ---


func start_absorption() -> void:
	states.transition(&"Absorbed")


func finish_absorption() -> void:
	Fx.burst(get_parent(), center(), data.color, 1.6 + data.radius)
	_defeat(true)
	remove_from_group(&"enemies")
	queue_free()


func _defeat(absorbed: bool) -> void:
	EventBus.enemy_defeated.emit(self, absorbed)
