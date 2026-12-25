class_name EnemySpawner
extends Node
## Создаёт врагов на улицах вокруг игрока. Счёт и расписание ведёт GameSession.

## Игрок выше этого считается забравшимся на крышу.
const ROOF_HEIGHT := 4.5
## Сколько секунд на крыше проходит, прежде чем за ним придут те, кто умеет лазать и летать.
const ROOF_PATIENCE := 3.0
## Каждый следующий босс крепче и бьёт сильнее: вампир к нему тоже вырос.
const BOSS_TOUGHNESS_STEP := 1.0
const BOSS_MIGHT := 1.15
const BOSS_MIGHT_STEP := 0.3

@export var enemy_scene: PackedScene
@export var boss_scene: PackedScene

@export_group("Количество")
@export var start_count := 6
@export var max_count := 24
## Раз в столько секунд предел врагов растёт на одного.
@export var growth_seconds := 12.0
@export var spawn_interval := 0.8
## Сколько обычных врагов остаётся во время боя с боссом.
@export var count_with_boss := 5

@export_group("Расстояние до игрока")
@export var min_distance := 18.0
@export var max_distance := 48.0

@export_group("Связи")
@export var session: GameSession
@export var city: City
@export var player: Player

var active := true
var roster: Array[EnemyData] = []
var bosses: Array[BossData] = []

var _dice := RandomNumberGenerator.new()
var _elapsed := 0.0
var _timer := 0.0
var _roof_time := 0.0
var _bosses_spawned := 0
var _boss_order: Array[BossData] = []


func _ready() -> void:
	roster = Router.location.roster
	bosses = Router.location.bosses
	session.boss_due.connect(_on_boss_due)


func _physics_process(delta: float) -> void:
	if not active or player.is_dead():
		return
	_elapsed += delta
	_timer -= delta
	var on_roof := player.global_position.y > ROOF_HEIGHT
	_roof_time = _roof_time + delta if on_roof else 0.0
	if _timer > 0.0:
		return
	_timer = spawn_interval
	if _is_roof_hunt():
		_recall_stranded()
	if get_tree().get_nodes_in_group(&"enemies").size() < _limit():
		spawn(_random_type(), random_point())


func spawn(data: EnemyData, at: Vector3) -> Enemy:
	var enemy: Enemy = enemy_scene.instantiate()
	enemy.data = data
	enemy.toughness = session.toughness()
	enemy.position = at
	get_parent().add_child(enemy)
	return enemy


func spawn_boss(data: BossData, at: Vector3) -> Boss:
	var boss: Boss = boss_scene.instantiate()
	boss.boss_data = data
	boss.toughness = 1.0 + BOSS_TOUGHNESS_STEP * _bosses_spawned
	boss.might = BOSS_MIGHT + BOSS_MIGHT_STEP * _bosses_spawned
	_bosses_spawned += 1
	boss.position = at
	get_parent().add_child(boss)
	EventBus.boss_appeared.emit(boss)
	return boss


func random_point() -> Vector3:
	var near := city.street_points.filter(
		func(point: Vector3) -> bool:
			var distance := point.distance_to(player.global_position)
			return distance >= min_distance and distance <= max_distance
	)
	return city.street_points.pick_random() if near.is_empty() else near.pick_random()


func _limit() -> int:
	var limit := mini(start_count + int(_elapsed / growth_seconds), max_count)
	return mini(limit, count_with_boss + 1) if session.boss else limit


func _is_roof_hunt() -> bool:
	return _roof_time > ROOF_PATIENCE


## Освобождает место для охотников на крышах: уводит одного из тех, кому туда не добраться.
func _recall_stranded() -> void:
	for enemy in Targeting.all(get_tree()):
		var stuck := not enemy.data.reaches_roofs() and enemy is not Boss
		if stuck and enemy.states.is_in(&"Chase") and not enemy.senses.sees_target():
			enemy.remove_from_group(&"enemies")
			enemy.queue_free()
			return


func _random_type() -> EnemyData:
	var unlocked := roster.filter(
		func(data: EnemyData) -> bool: return session.kills >= data.unlock_kills
	)
	if _is_roof_hunt():
		var hunters := unlocked.filter(func(data: EnemyData) -> bool: return data.reaches_roofs())
		unlocked = unlocked if hunters.is_empty() else hunters
	var weights := PackedFloat32Array()
	for data: EnemyData in unlocked:
		weights.append(data.spawn_chance(session.kills))
	return unlocked[_dice.rand_weighted(weights)]


## Первым выходит хозяин места, он в списке первый. Дальше боссы идут в случайном порядке
## и не повторяются, пока не выйдут все.
func _on_boss_due() -> void:
	if not active:
		return
	if _boss_order.is_empty():
		_boss_order = bosses.duplicate()
		_boss_order.shuffle()
		if _bosses_spawned == 0:
			_boss_order.erase(bosses[0])
			_boss_order.append(bosses[0])
	spawn_boss.call_deferred(_boss_order.pop_back(), random_point())
