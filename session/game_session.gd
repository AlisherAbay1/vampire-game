class_name GameSession
extends Node
## Ход партии: счёт побед и расписание боссов.

signal score_changed
signal boss_due

## Через сколько побед выходит первый босс.
@export var kills_per_boss := 100
## Каждый босс сильнее прошлого, поэтому и времени на подготовку больше: на столько побед.
@export var kills_step := 25

## Победы: и убитые, и поглощённые.
var kills := 0
var absorbed := 0
## Кровь, добытая за забег. В копилку уходит в конце.
var blood := 0
var boss: Boss = null
var bosses_beaten := 0
## Пока идёт испытание или бой за престол, обычный босс ждёт своей очереди.
var is_boss_held := false:
	set(is_held):
		is_boss_held = is_held
		_call_boss_if_due()
		score_changed.emit()

## Сколько крови уже лежит в копилке.
var _banked := 0
## Сколько побед осталось до босса. Пока босс жив, счёт стоит.
var _to_boss := 0
## Срок вышел, босс уже в пути.
var _is_boss_called := false
var _finished := false


func _enter_tree() -> void:
	# Раньше всех _ready: вампир спросит о прибавках уже там.
	Profile.begin_night()


func _ready() -> void:
	_to_boss = kills_per_boss
	EventBus.enemy_defeated.connect(_on_enemy_defeated)
	EventBus.boss_appeared.connect(_on_boss_appeared)


## Закрыли окно посреди забега: добыча всё равно остаётся у игрока.
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		finish()


func kills_to_boss() -> int:
	return _to_boss


func is_boss_fight() -> bool:
	return _is_boss_called or boss != null


## Босс уже вышел бы, но пока ждёт.
func is_boss_waiting() -> bool:
	return _to_boss <= 0 and not is_boss_fight()


## Кровь не за победу, а за дело: взятый район или свергнутого владыку.
func gain(amount: int) -> void:
	blood += amount
	score_changed.emit()


## Во сколько раз крепче враги на этом этапе партии.
func toughness() -> float:
	return 1.0 + kills * 0.008


## Забег окончен, добыча уходит в копилку. Повторный вызов ничего не делает.
func finish() -> void:
	_bank()
	_finished = true


## Партия не считается: добыча и рекорд не сохранятся.
func discard() -> void:
	_finished = true


## Кладёт в копилку то, чего там ещё нет.
func _bank() -> void:
	if _finished:
		return
	Profile.bank(Router.location.id, blood - _banked, kills)
	_banked = blood


func _on_boss_appeared(new_boss: Boss) -> void:
	boss = new_boss
	_is_boss_called = false
	score_changed.emit()


func _on_enemy_defeated(enemy: Enemy, was_absorbed: bool) -> void:
	kills += 1
	blood += ceili(enemy.data.blood * (0.4 if was_absorbed else 0.2) * _greed(enemy))
	if was_absorbed:
		absorbed += 1
	if enemy == boss:
		_end_boss_fight()
	elif not is_boss_fight():
		_count_to_boss()
	score_changed.emit()


## Во сколько раз больше крови приносит победа благодаря купленному.
func _greed(enemy: Enemy) -> float:
	var greed := 1.0 + Profile.bonus(UpgradeData.Effect.RICH_BLOOD)
	return greed + Profile.bonus(UpgradeData.Effect.BOSS_HUNTER) if enemy is Boss else greed


## Отсчёт до следующего босса начинается только теперь.
func _end_boss_fight() -> void:
	var beaten := boss
	boss = null
	bosses_beaten += 1
	_to_boss = kills_per_boss + kills_step * bosses_beaten
	EventBus.boss_defeated.emit(beaten)
	# До следующего босса далеко: если игра вылетит, пропадёт только остаток.
	_bank()


func _count_to_boss() -> void:
	_to_boss = maxi(_to_boss - 1, 0)
	_call_boss_if_due()


func _call_boss_if_due() -> void:
	if is_boss_waiting() and not is_boss_held:
		_is_boss_called = true
		boss_due.emit()
