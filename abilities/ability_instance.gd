class_name AbilityInstance
extends RefCounted
## Способность в руках игрока: уровень и перезарядка.

var data: AbilityData
var level := 1
var cooldown_left := 0.0
var active_left := 0.0


func _init(ability: AbilityData, start_level := 1) -> void:
	data = ability
	level = mini(start_level, AbilityData.MAX_LEVEL)


## recharge: во сколько раз быстрее идёт перезарядка.
func tick(delta: float, recharge := 1.0) -> void:
	if active_left > 0.0:
		active_left = maxf(active_left - delta, 0.0)
		if active_left <= 0.0:
			cooldown_left = data.cooldown
		return
	cooldown_left = maxf(cooldown_left - delta * recharge, 0.0)


func is_ready() -> bool:
	return cooldown_left <= 0.0 and active_left <= 0.0


func is_active() -> bool:
	return active_left > 0.0


func start() -> void:
	active_left = data.active_time()
	if active_left <= 0.0:
		cooldown_left = data.cooldown


func level_up() -> void:
	level = mini(level + 1, AbilityData.MAX_LEVEL)
