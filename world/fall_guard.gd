class_name FallGuard
extends Node
## Страховка: кто провалился под карту, возвращается на ближайшую улицу.
## Без неё провалившийся босс остановил бы весь забег.

const DEPTH := -8.0
const CHECK_TIME := 0.5
const GROUPS: Array[StringName] = [&"player", &"enemies", Allegiance.THRALLS]

@export var city: City

var _until_check := CHECK_TIME


func _physics_process(delta: float) -> void:
	_until_check -= delta
	if _until_check > 0.0:
		return
	_until_check = CHECK_TIME
	for group in GROUPS:
		for actor: Actor in get_tree().get_nodes_in_group(group):
			if actor.global_position.y < DEPTH:
				actor.velocity = Vector3.ZERO
				actor.global_position = city.nearest_street(actor.global_position)
