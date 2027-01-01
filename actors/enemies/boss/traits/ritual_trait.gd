class_name RitualTrait
extends BossTrait
## Ритуал: вокруг босса встают тотемы. Не успел разбить за отведённое время, и каждый
## уцелевший лечит босса и приводит его в ярость. Разбил все, и босс выдыхается.

const TOTEM: EnemyData = preload("res://actors/enemies/data/totem.tres")
const COUNT := 3
const DISTANCE := 10.0
const PAUSE := 26.0
const TIME := 11.0
const HEALING := 0.06
const FRENZY_TIME := 7.0
const FRENZY_POWER := 1.2
const THREAD_GAP := 0.5

var _wait := PAUSE * 0.4
var _time_left := 0.0
var _thread_left := 0.0
var _totems: Array[Enemy] = []


func title() -> String:
	return "Ритуал"


func is_going() -> bool:
	return _time_left > 0.0


func _physics_process(delta: float) -> void:
	if is_going():
		_continue(delta)
		return
	_wait -= delta
	if _wait <= 0.0 and is_awake():
		_begin()


## Забег закрывают, и тотемы уходят вместе с ним. Рассыпаться им уже негде.
func _exit_tree() -> void:
	for totem in _standing():
		totem.queue_free()


func on_defeat(_absorbed: bool) -> void:
	_topple()


func on_stage() -> void:
	_time_left = 0.0
	_topple()


func _begin() -> void:
	_wait = PAUSE
	_time_left = TIME
	EventBus.notice.emit("Ритуал: разбей тотемы!", boss.data.color)
	var turn := randf() * TAU
	for i in COUNT:
		var out := Vector3.FORWARD.rotated(Vector3.UP, turn + TAU * i / COUNT) * DISTANCE
		var at := Surface.below(boss.get_world_3d(), boss.global_position + out + Vector3.UP * 2.0)
		var totem := boss.spawner.spawn(TOTEM, at + Vector3.UP * 0.1)
		totem.rise_from_ground()
		_totems.append(totem)


func _continue(delta: float) -> void:
	_time_left -= delta
	var alive := _standing()
	if alive.is_empty():
		_time_left = 0.0
		boss.collapse()
		return
	_thread_left -= delta
	if _thread_left <= 0.0:
		_thread_left = THREAD_GAP
		for totem in alive:
			var tip := totem.global_position + Vector3.UP * totem.data.height
			SpellFx.streak(boss.get_parent(), tip, boss.center(), boss.data.color, 0.07, THREAD_GAP)
	if _time_left <= 0.0:
		_complete(alive)


func _complete(alive: Array[Enemy]) -> void:
	EventBus.notice.emit("Ритуал завершён", boss.data.color)
	boss.health.heal(boss.health.maximum * HEALING * alive.size())
	boss.enter_frenzy(FRENZY_TIME, FRENZY_POWER)
	for totem in alive:
		SpellFx.drain(boss.get_parent(), totem.center(), boss, boss.data.color, 0.7)
	_topple()


func _topple() -> void:
	for totem in _standing():
		totem.perish()
	_totems.clear()


## Ослабленный тотем уже ничего не питает.
func _standing() -> Array[Enemy]:
	var standing: Array[Enemy] = []
	for totem: Variant in _totems:
		if is_instance_valid(totem) and totem.is_alive() and not totem.can_be_absorbed():
			standing.append(totem)
	_totems = standing
	return standing
