class_name HuntDirector
extends Node
## Режиссёр охоты: решает, кто, когда и где выйдет на вампира. Самих врагов создаёт EnemySpawner,
## срок боссов назначает GameSession.

## Игрок выше этого считается забравшимся на крышу.
const ROOF_HEIGHT := 4.5
## Сколько секунд на крыше проходит, прежде чем за ним придут те, кто умеет лазать и летать.
const ROOF_PATIENCE := 3.0

@export_group("Количество")
@export var start_count := 6
@export var max_count := 24
## Раз в столько секунд предел врагов растёт на одного.
@export var growth_seconds := 12.0
@export var spawn_interval := 0.8
## Сколько обычных врагов остаётся во время боя с боссом.
@export var count_with_boss := 5

@export_group("Связи")
@export var session: GameSession
@export var spawner: EnemySpawner
@export var player: Player

var active := true
var roster: Array[EnemyData] = []
var bosses: Array[BossData] = []

var _dice := RandomNumberGenerator.new()
var _elapsed := 0.0
var _timer := 0.0
var _roof_time := 0.0
var _boss_order: Array[BossData] = []
var _host_came := false


func _ready() -> void:
	roster = Router.location.roster
	bosses = Router.location.bosses
	session.boss_due.connect(_on_boss_due)
	session.score_changed.connect(_harden)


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
	if Targeting.all(get_tree()).size() < _limit():
		spawner.spawn(_random_type(), spawner.random_point())


## Чем больше побед, тем крепче следующие враги.
func _harden() -> void:
	spawner.toughness = session.toughness()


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
		if not _host_came:
			_host_came = true
			_boss_order.erase(bosses[0])
			_boss_order.append(bosses[0])
	spawner.spawn_boss.call_deferred(_boss_order.pop_back(), spawner.random_point())
