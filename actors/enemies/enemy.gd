class_name Enemy
extends Actor
## Враг. Решения принимают состояния (States), удары описаны в EnemyData,
## здесь только тело: движение, получение урона и то, чем пользуются состояния.

## При такой доле здоровья враг слабеет и его можно поглотить.
const WEAK_SHARE := 0.3
## На какую долю роста затягивает трясина.
const MIRE_DEPTH := 0.4

@export var data: EnemyData

## Множитель здоровья: растёт по ходу игры.
var toughness := 1.0
## На кого охотится. Выбирает Allegiance.
var target: Actor
var attack_cooldown := 0.0

@onready var health: HealthComponent = $Health
@onready var status: StatusComponent = $Status
@onready var states: StateMachine = $States
@onready var allegiance: Allegiance = $Allegiance
@onready var mover: EnemyMover = $Mover
@onready var model: MonsterModel = $Model
@onready var hint: Label3D = $Hint
@onready var _collision: CollisionShape3D = $Collision


func _ready() -> void:
	target = get_tree().get_first_node_in_group(&"player")
	attack_cooldown = randf_range(0.3, 1.0)
	hint.visible = false
	status.changed.connect(_on_status_changed)
	status.ticked.connect(_on_status_tick)
	apply_data(data)
	states.start()


func _physics_process(delta: float) -> void:
	allegiance.update(delta)
	mover.begin_frame()
	attack_cooldown -= delta
	_sink(delta)
	if not status.is_immobilized():
		states.physics_update(delta)
	mover.finish_frame(delta)
	model.grounded = is_on_floor() or mover.airborne
	model.climbing = mover.is_climbing()
	model.gaze = _gaze()
	model.animate(Vector2(mover.wanted.x, mover.wanted.z).length(), delta)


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
	mover.setup(data)


# --- Сведения о себе и цели ---


func center() -> Vector3:
	return global_position + Vector3.UP * data.height * 0.55


func girth() -> float:
	return maxf(data.radius - 0.4, 0.0)


## Расстояние от точки до края врага.
func gap_to(point: Vector3) -> float:
	var foot := global_position
	foot.y = clampf(point.y, foot.y, foot.y + data.height)
	return foot.distance_to(point) - data.radius


func to_target() -> Vector3:
	var to := target.global_position - global_position
	to.y = 0.0
	return to


## Расстояние до жертвы с учётом высоты: до стоящего на крыше так просто не дотянуться.
func target_distance() -> float:
	var foot := global_position.y
	var rise := target.global_position.y
	var gap := rise - clampf(rise, foot - 1.0, foot + data.height * 0.8)
	return Vector2(maxf(to_target().length() - target.girth(), 0.0), gap).length()


## Куда целиться: в грудь жертве.
func target_point() -> Vector3:
	return target.center()


func sees_target() -> bool:
	var from := global_position + Vector3.UP * minf(data.height * 0.75, 2.2)
	return Targeting.is_clear(get_world_3d(), from, target_point())


func is_alive() -> bool:
	return not (states.is_in(&"Dead") or states.is_in(&"Absorbed"))


func is_dead() -> bool:
	return not is_alive()


func can_be_absorbed() -> bool:
	return states.is_in(&"Weakened")


## Куда повернуть голову, чтобы смотреть на жертву.
func _gaze() -> Vector2:
	if not is_alive():
		return Vector2.ZERO
	var to := model.global_basis.inverse() * (target_point() - center())
	if to.z > 0.0:
		return Vector2.ZERO
	var pitch := atan2(to.y, Vector2(to.x, to.z).length())
	return Vector2(clampf(atan2(-to.x, -to.z), -1.1, 1.1), clampf(pitch, -0.7, 0.7))


# --- Выбор атаки ---


func face(dir: Vector3, weight: float) -> void:
	if dir.length() > 0.05:
		var angle := atan2(-dir.x, -dir.z)
		model.rotation.y = lerp_angle(model.rotation.y, angle, clampf(weight, 0.0, 1.0))


func in_attack_range(distance: float) -> bool:
	return data.attacks.any(
		func(attack: EnemyAttack) -> bool:
			# Дальние приёмы с минимальной дистанцией не повод стоять и ждать перезарядки.
			var ready := attack_cooldown <= 0.0 or attack.min_distance <= 0.0
			return ready and _can_use(attack, distance)
	)


## Случайная из подходящих атак с учётом их веса.
func pick_attack(distance: float) -> EnemyAttack:
	var fitting := data.attacks.filter(_can_use.bind(distance))
	var weights := PackedFloat32Array()
	for attack: EnemyAttack in fitting:
		weights.append(attack.weight)
	return fitting[RandomNumberGenerator.new().rand_weighted(weights)]


## Луч зрения дорогой, поэтому он проверяется последним.
func _can_use(attack: EnemyAttack, distance: float) -> bool:
	if allegiance.fights_monsters() and not attack.suits_thralls():
		return false
	return attack.fits(distance) and (not attack.needs_sight() or sees_target())


# --- Получение урона ---


func take_hit(hit: Hit) -> void:
	if not is_vulnerable():
		return
	for effect in hit.statuses:
		status.apply(effect, hit.amount)
	mover.push(hit.push)
	model.flinch(hit.push, hit.amount / maxf(health.maximum, 1.0) * 6.0)
	Fx.blood(get_parent(), _wound(hit), hit.push, data.blood_color, 0.6 + data.radius)
	EventBus.enemy_hurt.emit(self, hit)
	_lose_health(hit.amount)


## Место раны: на поверхности тела со стороны удара.
func _wound(hit: Hit) -> Vector3:
	if hit.source == Vector3.INF:
		return center()
	var to := hit.source - global_position
	to.y = 0.0
	return center() + to.normalized() * data.radius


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
	if allegiance.is_thrall:
		health.damage(amount)
		if health.current <= 0.0:
			perish()
		return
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


## Гибель без награды: слуга отслужил своё.
func perish() -> void:
	states.transition(&"Dead")


## Воскрешённый и призванный встают из земли.
func rise_from_ground() -> void:
	model.position.y = -data.height
	var glow := allegiance.aura()
	Fx.runes(get_parent(), global_position + Vector3.UP * 0.1, data.color, glow, 2.5, 1.2)
	Fx.pillar(get_parent(), global_position, glow, data.color, 0.9 + data.radius, 7.0)


## Трясина затягивает, а воскрешённый поднимается из-под земли.
func _sink(delta: float) -> void:
	var depth := 0.0
	if status.has(StatusEffect.Kind.MIRE):
		depth = data.height * MIRE_DEPTH
	model.position.y = move_toward(model.position.y, -depth, data.height * delta)


func _on_status_changed() -> void:
	model.set_frozen(status.is_immobilized())
	model.set_aura(allegiance.aura())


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
