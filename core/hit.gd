class_name Hit
extends RefCounted
## Одно попадание: сколько урона, откуда, куда толкает и что накладывает.

var amount := 0.0
var push := Vector3.ZERO
var source := Vector3.INF
var statuses: Array[StatusEffect] = []


func _init(damage: float, push_velocity := Vector3.ZERO, from := Vector3.INF) -> void:
	amount = damage
	push = push_velocity
	source = from


func with_statuses(effects: Array[StatusEffect]) -> Hit:
	statuses = effects
	return self
