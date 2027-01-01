class_name Hit
extends RefCounted
## Одно попадание: сколько урона, откуда, куда толкает и что накладывает.

var amount := 0.0
var push := Vector3.ZERO
var source := Vector3.INF
var statuses: Array[StatusEffect] = []
## Кто бил. К мигу попадания его может уже не быть.
var author: Node
## Попал в жилу: урон втрое больше.
var is_critical := false
## Прошёл мимо: враг увернулся, стал тенью или закрылся. Тогда ничего не накладывает.
var is_missed := false
## Каким приёмом: у всех клинков одного приёма номер общий, 0 значит сам по себе.
var blow := 0


func _init(damage: float, push_velocity := Vector3.ZERO, from := Vector3.INF) -> void:
	amount = damage
	push = push_velocity
	source = from


## attack: приём врага, частью которого был этот удар.
func by(who: Node, attack: Object) -> Hit:
	author = who
	blow = hash([who.get_instance_id(), attack.get_instance_id()])
	return self


func with_statuses(effects: Array[StatusEffect]) -> Hit:
	statuses = effects
	return self
