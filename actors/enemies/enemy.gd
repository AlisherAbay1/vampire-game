class_name Enemy
extends Actor
## Враг. Решения принимают состояния (States), удары описаны в EnemyData,
## зрением и выбором атаки занят EnemySenses, ранами EnemyWounds. Здесь только тело.

const WEAK_SHARE := 0.3
## На какую долю роста затягивает трясина.
const MIRE_DEPTH := 0.4

@export var data: EnemyData

## Кто создал врага: через него враг знает город и вампира и зовёт подмогу.
var spawner: EnemySpawner
## Множитель здоровья: растёт по ходу игры.
var toughness := 1.0
## Множитель урона, у боссов растёт от раза к разу.
var might := 1.0
## На кого охотится. Выбирает Allegiance.
var target: Actor
var attack_cooldown := 0.0

@onready var health: HealthComponent = $Health
@onready var status: StatusComponent = $Status
@onready var states: StateMachine = $States
@onready var senses: EnemySenses = $Senses
@onready var wounds: EnemyWounds = $Wounds
@onready var allegiance: Allegiance = $Allegiance
@onready var mover: EnemyMover = $Mover
@onready var model: MonsterModel = $Model
@onready var hint: Label3D = $Hint
@onready var _collision: CollisionShape3D = $Collision


func _ready() -> void:
	target = spawner.player
	attack_cooldown = randf_range(0.3, 1.0)
	hint.visible = false
	status.changed.connect(_on_status_changed)
	apply_data(data)
	states.start()


func _physics_process(delta: float) -> void:
	model.begin_step()
	allegiance.update(delta)
	_react()
	mover.begin_frame()
	attack_cooldown -= delta
	_sink(delta)
	if not status.is_immobilized():
		states.physics_update(delta)
	mover.finish_frame(delta)
	model.grounded = is_on_floor() or mover.airborne
	model.climbing = mover.is_climbing()
	model.gaze = senses.gaze()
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
	if data.essence:
		model.set_coat(data.essence, data.accent_essence)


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


func is_alive() -> bool:
	return not (states.is_in(&"Dead") or states.is_in(&"Absorbed"))


func is_dead() -> bool:
	return not is_alive()


func can_be_absorbed() -> bool:
	return states.is_in(&"Weakened")


func face(dir: Vector3, weight: float) -> void:
	if dir.length() > 0.05:
		var angle := atan2(-dir.x, -dir.z)
		model.rotation.y = lerp_angle(model.rotation.y, angle, clampf(weight, 0.0, 1.0))


# --- Получение урона ---


func take_hit(hit: Hit) -> void:
	wounds.take(hit)


func is_vulnerable() -> bool:
	return is_alive()


## Сколько урона дойдёт до здоровья. Обычный враг принимает всё.
func soften(amount: float) -> float:
	return amount


## Во сколько раз короче паузы между ударами.
func tempo() -> float:
	return 1.0


func strength() -> float:
	return might


## При такой доле здоровья враг слабеет.
func weak_share() -> float:
	return WEAK_SHARE


## Гибель без награды: слуга отслужил своё.
func perish() -> void:
	data.erupt(get_parent(), global_position, 2.0 + data.radius)
	states.transition(&"Dead")


## Воскрешённый и призванный встают из земли.
func rise_from_ground() -> void:
	model.position.y = -data.height
	var glow := allegiance.aura()
	Fx.runes(get_parent(), global_position + Vector3.UP * 0.1, data.color, glow, 2.5, 1.2)
	Fx.pillar(get_parent(), global_position, glow, data.color, 0.9 + data.radius, 7.0)


## Что существо делает по собственной воле раньше любого состояния. Нужно боссам.
func _react() -> void:
	pass


## Трясина затягивает, а воскрешённый поднимается из-под земли.
func _sink(delta: float) -> void:
	var depth := 0.0
	if status.has(StatusEffect.Kind.MIRE):
		depth = data.height * MIRE_DEPTH
	model.position.y = move_toward(model.position.y, -depth, data.height * delta)


func _on_status_changed() -> void:
	model.set_frozen(status.is_immobilized())
	model.set_aura(allegiance.aura())


## Здоровье кончилось: обычный враг слабеет и ждёт, пока его поглотят или добьют.
func exhaust() -> void:
	states.transition(&"Weakened")


# --- Поглощение ---


func start_absorption() -> void:
	states.transition(&"Absorbed")


func finish_absorption() -> void:
	Fx.burst(get_parent(), center(), data.color, 1.6 + data.radius)
	defeat(true)
	remove_from_group(&"enemies")
	queue_free()


## Победа засчитана: врага добили или поглотили.
func defeat(absorbed: bool) -> void:
	EventBus.enemy_defeated.emit(self, absorbed)
