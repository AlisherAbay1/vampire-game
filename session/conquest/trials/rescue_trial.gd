class_name RescueTrial
extends Trial
## Уберечь пленника. К печати прикован сородич, и толпа рвётся к нему, а не к вампиру.
## Продержится, пока не лопнут цепи, и останется с вампиром до конца ночи.

signal freed(place: Vector3)

const KIN := preload("res://actors/enemies/data/fallen_vampire.tres")
const SECONDS := 34.0
const SECONDS_PER_RANK := 3.0
const HEALTH := 1500.0
const HEALTH_PER_RANK := 200.0
## Пленника нельзя убить разом: есть время прибежать.
const WARD_DEPTH := 0.1
const WARD_REFILL := 0.05
const PACK_TIME := 7.0
const CHAINS := 4
const CHAIN_REACH := 3.6
const CHAIN_HEIGHT := 3.2
const CHAIN_COLOR := Color(1.0, 0.78, 0.35)

var _captive: Enemy
var _chains: Array[ChainLine] = []
var _time_left := 0.0
var _full_time := 0.0
var _pack_left := 1.0


func _ready() -> void:
	_full_time = SECONDS + SECONDS_PER_RANK * rank
	_time_left = _full_time
	_captive = spawner.spawn(_bound(), global_position)
	_captive.allegiance.enthrall(INF, 1.0)
	_captive.allegiance.is_lure = true
	_captive.adopt(WardHabit.create(WARD_DEPTH, WARD_REFILL))
	_captive.health.setup(HEALTH + HEALTH_PER_RANK * rank)
	_captive.model.kneeling = true
	for i in CHAINS:
		_forge_chain(i)


func goal() -> String:
	return "Защити пленника"


func state() -> String:
	return "Цепи лопнут через %d с. Его здоровье: %d%%" % [ceili(_time_left), _health_percent()]


func progress() -> float:
	return 1.0 - _time_left / _full_time


func marks() -> Array[Node3D]:
	return _mark(_captive)


func dismiss() -> void:
	if is_instance_valid(_captive) and _captive.is_alive():
		_captive.perish()
	super()


func _physics_process(delta: float) -> void:
	if not is_instance_valid(_captive) or _captive.is_dead():
		_lose("Пленник погиб")
		return
	_time_left -= delta
	_pack_left -= delta
	if _pack_left <= 0.0:
		_pack_left = PACK_TIME / (1.0 - mercy)
		_call_pack(2 + rank, 14.0, 26.0)
	if _time_left <= 0.0:
		_free()


func _free() -> void:
	var at := _captive.global_position
	for chain in _chains:
		Fx.sparks(get_parent(), chain.global_position, CHAIN_COLOR, 2.0)
	_captive.remove_from_group(Allegiance.THRALLS)
	_captive.queue_free()
	freed.emit(at)
	_win()


func _health_percent() -> int:
	return ceili(_captive.health.share() * 100.0) if is_instance_valid(_captive) else 0


## Прикованный не летает, не ходит и не бьёт.
func _bound() -> EnemyData:
	var data: EnemyData = KIN.duplicate()
	data.title = "Пленник"
	data.speed = 0.0
	data.travel = EnemyData.Travel.GROUND
	data.attacks = []
	data.habits = []
	return data


func _forge_chain(index: int) -> void:
	var out := Vector3.FORWARD.rotated(Vector3.UP, TAU * (index + 0.5) / CHAINS) * CHAIN_REACH
	var chain := ChainLine.create(self, CHAIN_COLOR)
	chain.stretch(global_position + out, _captive.center() + out.normalized() * 0.3, 1.6, 0.4)
	_chains.append(chain)
