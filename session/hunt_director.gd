class_name HuntDirector
extends Node
## Режиссёр охоты: решает, кто, когда и где выйдет на вампира. Самих врагов создаёт EnemySpawner,
## срок боссов назначает GameSession.

## Игрок выше этого считается забравшимся на крышу.
const ROOF_HEIGHT := 4.5
## Сколько секунд на крыше проходит, прежде чем за ним придут те, кто умеет лазать и летать.
const ROOF_PATIENCE := 3.0
## Стая выходит плотно: каждый не дальше этого от общей точки.
const PACK_SPREAD := 2.8
## После стольких побед толпа хитра в полную силу.
const CUNNING_KILLS := 250.0
## Из стольких улиц стая выбирает, откуда выйти.
const DOORS := 3

@export var pace := HuntPace.new()

@export_group("Связи")
@export var session: GameSession
@export var spawner: EnemySpawner
@export var player: Player

var active := true
## Насколько гуще толпа сейчас: испытание печати стягивает врагов, взятый район их отпугивает.
var pressure := 1.0
var roster: Array[EnemyData] = []
var bosses: Array[BossData] = []

var _dice := RandomNumberGenerator.new()
## Стая, которая ещё выходит: по одному врагу за кадр, чтобы игра не дёрнулась.
var _pack: Array[EnemyData] = []
var _pack_place := Vector3.ZERO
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
		_pack.clear()
		return
	_elapsed += delta
	_timer -= delta
	_release_pack()
	var on_roof := player.global_position.y > ROOF_HEIGHT
	_roof_time = _roof_time + delta if on_roof else 0.0
	if _timer > 0.0:
		return
	_timer = pace.interval(session.kills) / pressure
	if _is_roof_hunt():
		_recall_stranded()
	_gather_pack()


## Собирает стаю на одной улице, но не больше, чем сейчас уместится.
func _gather_pack() -> void:
	var room := _limit() - Targeting.all(get_tree()).size()
	_pack_place = _least_guarded()
	for i in mini(pace.pack_size(session.kills, _dice), room):
		_pack.append(_random_type())


## Улица с той стороны, где вокруг вампира свободнее: так кольцо замыкается.
func _least_guarded() -> Vector3:
	var best := spawner.random_point()
	for i in DOORS - 1:
		var other := spawner.random_point()
		if spawner.mind.load_at(other) < spawner.mind.load_at(best):
			best = other
	return best


## Зовёт стаю к этому месту, сколько бы врагов ни было вокруг. Выйдут они по одному за кадр.
func send_pack(count: int, place: Vector3) -> void:
	_pack_place = place
	for i in count:
		_pack.append(_random_type())


func _release_pack() -> void:
	if _pack.is_empty():
		return
	var aside := Vector3.FORWARD.rotated(Vector3.UP, _dice.randf() * TAU)
	spawner.spawn(_pack.pop_back(), _pack_place + aside * _dice.randf_range(0.0, PACK_SPREAD))


## Чем больше побед, тем крепче следующие враги и тем хитрее вся толпа.
func _harden() -> void:
	spawner.toughness = session.toughness()
	spawner.mind.cunning = clampf(session.kills / CUNNING_KILLS, 0.0, 1.0)


func _limit() -> int:
	if session.is_boss_fight():
		return pace.limit_with_boss(session.kills)
	var usual := pace.limit(session.kills, _elapsed)
	return mini(int(usual * pressure), maxi(usual, pace.most()))


func _is_roof_hunt() -> bool:
	return _roof_time > ROOF_PATIENCE


## Освобождает место для охотников на крышах: уводит одного из тех, кому туда не добраться.
func _recall_stranded() -> void:
	for enemy in Targeting.all(get_tree()):
		var stuck := not enemy.data.reaches_roofs() and enemy is not Boss
		if (
			stuck
			and not enemy.is_quarry
			and enemy.states.is_in(&"Chase")
			and not enemy.senses.sees_target()
		):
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
