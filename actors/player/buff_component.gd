class_name BuffComponent
extends Node
## Временные усиления и ослабления игрока.

## Источник -> {time, speed, damage}
var _active := {}


func _physics_process(delta: float) -> void:
	for source: StringName in _active.keys():
		_active[source].time -= delta
		if _active[source].time <= 0.0:
			_active.erase(source)


func apply(source: StringName, time: float, speed := 1.0, damage := 1.0) -> void:
	_active[source] = {"time": time, "speed": speed, "damage": damage}


func speed_scale() -> float:
	return _product("speed")


func damage_scale() -> float:
	return _product("damage")


func _product(key: String) -> float:
	var result := 1.0
	for buff: Dictionary in _active.values():
		result *= buff[key]
	return result
