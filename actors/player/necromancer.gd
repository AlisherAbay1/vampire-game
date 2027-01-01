class_name Necromancer
extends Node
## Власть над павшими: помнит, где кто умер, поднимает их на службу и держит свиту.

signal raised(thrall: Enemy)
## Павший встал по обряду, а не пришёл по призыву.
signal risen(thrall: Enemy)

const REACH := 16.0
const MAX_SOULS := 16
## Во сколько раз слуга бьёт сильнее, чем при жизни: у монстров больше здоровья, чем у вампира.
const THRALL_POWER := 1.5

## Насколько сильнее слуги за каждый уровень власти над мёртвыми.
const POWER_PER_RANK := 0.2

## Через него слуги приходят в мир. Назначает Run.
var spawner: EnemySpawner
## Сколько секунд ещё можно воскрешать.
var rite_left := 0.0

var _souls: Array[Soul] = []
var _limit := 0
var _service := 0.0
var _strength := 1.0
## Чья природа достаётся поднятым.
var _essences: Array[AbilityData] = []

@onready var _player: Player = owner


func _ready() -> void:
	EventBus.enemy_defeated.connect(_on_enemy_defeated)


func _physics_process(delta: float) -> void:
	if rite_left <= 0.0:
		return
	rite_left -= delta
	if rite_left <= 0.0:
		_reveal_souls(false)


## Открывает обряд. limit: сколько слуг служит разом, service: сколько секунд служит каждый.
func open_rite(
	seconds: float, limit: int, service: float, strength: float, essences: Array[AbilityData] = []
) -> void:
	_essences = essences
	rite_left = seconds
	_limit = limit + int(Profile.bonus(UpgradeData.Effect.DEAD_LORD))
	_service = service
	_strength = strength
	_reveal_souls(true)


func is_rite_open() -> bool:
	return rite_left > 0.0


## Душа, которую игрок поднимет следующей: ближняя к нему и к прицелу.
func find_soul() -> Soul:
	var best: Soul = null
	var best_score := INF
	for soul in _alive_souls():
		var to := soul.global_position - _player.global_position
		var distance := to.length()
		var score := distance * (2.0 - to.normalized().dot(_player.look_forward()))
		if distance <= REACH and score < best_score:
			best = soul
			best_score = score
	return best


## Поднимает павшего, пока открыт обряд.
func raise_nearest() -> Enemy:
	if not is_rite_open():
		return null
	var soul := find_soul()
	if soul == null:
		return null
	var thralls := servants()
	if thralls.size() >= _limit:
		_oldest(thralls).perish()
	var body := InfusedForm.of(soul.data, _essences)
	var thrall := serve(body, soul.global_position, _service, _strength)
	risen.emit(thrall)
	_souls.erase(soul)
	soul.queue_free()
	return thrall


## Поднятые и призванные. Вечный спутник места среди них не занимает.
func servants() -> Array[Enemy]:
	return Targeting.thralls(get_tree()).filter(
		func(thrall: Enemy) -> bool: return not thrall.allegiance.is_eternal()
	)


## Существо сразу встаёт на сторону вампира.
func serve(data: EnemyData, at: Vector3, seconds: float, strength: float) -> Enemy:
	var thrall := spawner.spawn(data, at)
	var power := 1.0 + Profile.bonus(UpgradeData.Effect.DEAD_LORD) * POWER_PER_RANK
	thrall.allegiance.enthrall(seconds, strength * THRALL_POWER * power)
	thrall.rise_from_ground()
	raised.emit(thrall)
	return thrall


## Забирает души вокруг точки и возвращает места, где они лежали.
func spend_souls(point: Vector3, radius: float) -> Array[Vector3]:
	var places: Array[Vector3] = []
	for soul in _alive_souls():
		if soul.global_position.distance_to(point) <= radius:
			places.append(soul.global_position)
			_souls.erase(soul)
			soul.queue_free()
	return places


func _alive_souls() -> Array[Soul]:
	_souls = _souls.filter(func(soul: Variant) -> bool: return is_instance_valid(soul))
	return _souls.duplicate()


func _oldest(thralls: Array[Enemy]) -> Enemy:
	var oldest := thralls[0]
	for thrall in thralls:
		if thrall.allegiance.time_left < oldest.allegiance.time_left:
			oldest = thrall
	return oldest


func _reveal_souls(shown: bool) -> void:
	for soul in _alive_souls():
		soul.reveal(shown)


## От поглощённого души не остаётся: её уже выпили.
func _on_enemy_defeated(enemy: Enemy, absorbed: bool) -> void:
	if absorbed or enemy is Boss:
		return
	var soul := Soul.new()
	soul.data = enemy.data
	soul.position = Surface.below(enemy.get_world_3d(), enemy.global_position)
	enemy.get_parent().add_child(soul)
	if is_rite_open():
		soul.reveal(true)
	_souls = _alive_souls()
	_souls.append(soul)
	if _souls.size() > MAX_SOULS:
		_souls.pop_front().queue_free()
