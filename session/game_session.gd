class_name GameSession
extends Node
## Ход партии: счёт побед и расписание боссов.

signal score_changed
signal boss_due

## Через сколько побед выходит босс.
@export var kills_per_boss := 100

## Победы: и убитые, и поглощённые.
var kills := 0
var absorbed := 0
## Кровь, добытая за забег. В копилку уходит в конце.
var blood := 0
var boss: Boss = null

## Сколько крови уже лежит в копилке.
var _banked := 0
var _next_boss := 0
var _finished := false


func _ready() -> void:
	_next_boss = kills_per_boss
	EventBus.enemy_defeated.connect(_on_enemy_defeated)
	EventBus.boss_appeared.connect(func(new_boss: Boss) -> void: boss = new_boss)


## Закрыли окно посреди забега: добыча всё равно остаётся у игрока.
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		finish()


func kills_to_boss() -> int:
	return maxi(_next_boss - kills, 0)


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


func _on_enemy_defeated(enemy: Enemy, was_absorbed: bool) -> void:
	kills += 1
	blood += ceili(enemy.data.blood * (0.4 if was_absorbed else 0.2))
	if was_absorbed:
		absorbed += 1
	if enemy == boss:
		EventBus.boss_defeated.emit(boss)
		boss = null
		# До следующего босса далеко: если игра вылетит, пропадёт только остаток.
		_bank()
	if boss == null and kills >= _next_boss:
		_next_boss += kills_per_boss
		boss_due.emit()
	score_changed.emit()
