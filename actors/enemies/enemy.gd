class_name Enemy
extends Actor
## Враг. Решения принимают состояния (States), удары описаны в EnemyData, где быть и когда
## отступить, решает EnemyTactics, зрением и выбором атаки занят EnemySenses, ранами
## EnemyWounds. Здесь только тело.

const WEAK_SHARE := 0.3
## На какую долю роста затягивает трясина.
const MIRE_DEPTH := 0.4
## Столько здоровья получит поглотивший за каждый корень из здоровья жертвы.
const NOURISHMENT := 2.0
## Рядом со знаменем враг быстрее, чаще бьёт и крепче.
const INSPIRED_SPEED := 1.25
const INSPIRED_TEMPO := 0.7
const INSPIRED_WOUNDS := 0.65
const PHANTOM_LOOK := 0.45
## Во столько раз быстрее трясины ныряет под землю тот, кто умеет.
const DIVING_HASTE := 5.0

@export var data: EnemyData

## Кто создал врага: через него враг знает город и вампира и зовёт подмогу.
var spawner: EnemySpawner
## Множитель здоровья: растёт по ходу игры.
var toughness := 1.0
## Множитель урона, у боссов растёт от раза к разу.
var might := 1.0
var habits: Array[Habit] = []
## На кого охотится. Выбирает Allegiance.
var target: Actor
var attack_cooldown := 0.0
## Нужен для испытания печати: режиссёр охоты такого не уводит.
var is_quarry := false
## На сколько своих ростов ушёл под землю по своей воле. Там его ни увидеть, ни достать.
var sunk := 0.0
## Во сколько раз вырос за бой. Тело растёт вместе с видом.
var growth := 1.0:
	set(new_growth):
		var factor := new_growth / growth
		growth = new_growth
		data = data.grown(factor)
		model.scale *= factor
		_fit_body()

## Время и число шагов, пропущенных вдали или за спиной у вампира.
var _owed := 0.0
var _rested := randi() % 2
## Сколько ещё продержится призрак. У настоящих врагов бесконечность.
var _haunting_left := INF
var _inspired_left := 0.0
var _inspired_by := Color.TRANSPARENT

@onready var health: HealthComponent = $Health
@onready var status: StatusComponent = $Status
@onready var states: StateMachine = $States
@onready var senses: EnemySenses = $Senses
@onready var wounds: EnemyWounds = $Wounds
@onready var allegiance: Allegiance = $Allegiance
@onready var mover: EnemyMover = $Mover
@onready var tactics: EnemyTactics = $Tactics
@onready var model: MonsterModel = $Model
@onready var hint: Label3D = $Hint
@onready var _collision: CollisionShape3D = $Collision


func _ready() -> void:
	target = spawner.player
	attack_cooldown = randf_range(0.3, 1.0)
	hint.visible = false
	status.changed.connect(_on_status_changed)
	apply_data(data)
	for kind in data.habits:
		adopt(kind.new())
	states.start()


func _physics_process(delta: float) -> void:
	if _may_skip_step():
		_owed += delta
		return
	model.begin_step()
	delta += _owed
	_owed = 0.0
	allegiance.update(delta)
	_calm_down(delta)
	_wane(delta)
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
	_fit_body()
	if data.essence:
		model.set_coat(data.essence, data.accent_essence)


## Подгоняет тело под нынешние рост и ширину. Шире проложенных путей оно цеплялось бы за углы,
## а удары всё равно считаются от настоящей ширины, data.radius.
func _fit_body() -> void:
	var shape := CapsuleShape3D.new()
	shape.height = data.height
	shape.radius = minf(data.radius, CityNavigation.BIG_RADIUS)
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
	return is_alive() and not states.is_in(&"Buried")


## Это только призрак настоящего врага: ни награды, ни крови с него не взять.
func haunt(seconds: float) -> void:
	_haunting_left = seconds
	model.fade(PHANTOM_LOOK)


func is_phantom() -> bool:
	return _haunting_left < INF


## Сколько урона дойдёт до здоровья. hit пустой, когда ранит горение или яд.
func soften(amount: float, hit: Hit = null) -> float:
	for habit in habits:
		amount = habit.soften(amount, hit)
	return amount * (INSPIRED_WOUNDS if is_inspired() else 1.0)


## Во сколько раз короче паузы между ударами.
func tempo() -> float:
	return INSPIRED_TEMPO if is_inspired() else 1.0


## Во сколько раз быстрее обычного двигается.
func pace() -> float:
	return status.speed_scale() * (INSPIRED_SPEED if is_inspired() else 1.0)


func strength() -> float:
	return might


func adopt(habit: Habit) -> void:
	habit.body = self
	habits.append(habit)
	add_child(habit)


## Слуга служит хозяину, а не своим привычкам.
func drop_habits() -> void:
	for habit in habits:
		habit.queue_free()
	habits.clear()
	model.fade(0.0)


## Знаменосец поблизости. Кромка цвета знамени показывает, кого он подбодрил.
func inspire(seconds: float, color: Color) -> void:
	var was_inspired := is_inspired()
	_inspired_left = seconds
	_inspired_by = color
	if not was_inspired:
		_refresh_aura()


func is_inspired() -> bool:
	return _inspired_left > 0.0


func _wane(delta: float) -> void:
	_haunting_left -= delta
	if _haunting_left <= 0.0 and is_alive():
		perish()


func _calm_down(delta: float) -> void:
	if not is_inspired():
		return
	_inspired_left -= delta
	if not is_inspired():
		_inspired_by = Color.TRANSPARENT
		_refresh_aura()


## При такой доле здоровья враг слабеет.
func weak_share() -> float:
	return WEAK_SHARE + Profile.bonus(UpgradeData.Effect.FEAST)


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


## Кто далеко или за спиной, шагает реже, зато сразу за двоих или троих. Толпа вокруг вампира
## стоит процессору вдвое меньше, а сам он ничего не замечает.
func _may_skip_step() -> bool:
	_rested += 1
	if _rested < model.stride():
		return true
	_rested = 0
	return false


## Что существо делает по собственной воле раньше любого состояния. Нужно боссам.
func _react() -> void:
	pass


## Трясина затягивает, а воскрешённый поднимается из-под земли.
func _sink(delta: float) -> void:
	if sunk == 0.0 and model.position.y == 0.0 and not status.has(StatusEffect.Kind.MIRE):
		return
	var depth := sunk * data.height
	if status.has(StatusEffect.Kind.MIRE):
		depth = maxf(depth, data.height * MIRE_DEPTH)
	var haste := DIVING_HASTE if sunk > 0.0 or model.position.y < -data.height * 0.8 else 1.0
	model.position.y = move_toward(model.position.y, -depth, data.height * haste * delta)


func _on_status_changed() -> void:
	model.set_frozen(status.is_immobilized())
	_refresh_aura()


func _refresh_aura() -> void:
	var aura := allegiance.aura()
	model.set_aura(aura if aura.a > 0.0 else _inspired_by)


## Здоровье кончилось: обычный враг слабеет и ждёт, пока его поглотят или добьют.
func exhaust() -> void:
	states.transition(&"Weakened")


# --- Поглощение ---


## Чем сильнее жертва, тем сытнее: культист лечит немного, а дракон впятеро больше.
func nourishment() -> float:
	return NOURISHMENT * sqrt(data.health)


## Способность, которую вампир отнимет вместе с кровью, или null.
func gift(inventory: AbilityInventory) -> AbilityData:
	return data.pick_ability(inventory)


## На сколько уровней она вырастет от одной жертвы.
func gift_levels() -> int:
	return 1


func start_absorption() -> void:
	states.transition(&"Absorbed")


func finish_absorption() -> void:
	Fx.burst(get_parent(), center(), data.color, 1.6 + data.radius)
	defeat(true)
	remove_from_group(&"enemies")
	queue_free()


## Победа засчитана: врага добили или поглотили.
func defeat(absorbed: bool) -> void:
	for habit in habits:
		habit.on_defeat(absorbed)
	EventBus.enemy_defeated.emit(self, absorbed)
