class_name BuffComponent
extends Node
## Временные усиления и ослабления игрока.


class Buff:
	var time_left := 0.0
	var speed := 1.0
	var damage := 1.0


## У одного источника одно усиление, новое заменяет прежнее.
var _active: Dictionary[StringName, Buff] = {}


func _physics_process(delta: float) -> void:
	for source: StringName in _active.keys():
		_active[source].time_left -= delta
		if _active[source].time_left <= 0.0:
			_active.erase(source)


func apply(source: StringName, time: float, speed := 1.0, damage := 1.0) -> void:
	var buff := Buff.new()
	buff.time_left = time
	buff.speed = speed
	buff.damage = damage
	_active[source] = buff


func remove(source: StringName) -> void:
	_active.erase(source)


func speed_scale() -> float:
	var result := 1.0
	for source in _active:
		result *= _active[source].speed
	return result


func damage_scale() -> float:
	var result := 1.0
	for source in _active:
		result *= _active[source].damage
	return result
