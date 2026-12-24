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
var boss: Boss = null

var _next_boss := 0


func _ready() -> void:
	_next_boss = kills_per_boss
	EventBus.enemy_defeated.connect(_on_enemy_defeated)
	EventBus.boss_appeared.connect(func(new_boss: Boss) -> void: boss = new_boss)


func kills_to_boss() -> int:
	return maxi(_next_boss - kills, 0)


## Во сколько раз крепче враги на этом этапе партии.
func toughness() -> float:
	return 1.0 + kills * 0.008


func _on_enemy_defeated(enemy: Enemy, was_absorbed: bool) -> void:
	kills += 1
	if was_absorbed:
		absorbed += 1
	if enemy == boss:
		EventBus.boss_defeated.emit(boss)
		boss = null
	if boss == null and kills >= _next_boss:
		_next_boss += kills_per_boss
		boss_due.emit()
	score_changed.emit()
