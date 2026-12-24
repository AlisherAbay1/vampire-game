class_name AttackVariant
extends Resource
## Один вариант приёма: три позы. Кость -> поворот в радианах.

@export var raised: Dictionary[String, Vector3] = {}
@export var strike: Dictionary[String, Vector3] = {}
@export var follow: Dictionary[String, Vector3] = {}


func stages() -> Array[Dictionary]:
	return [raised, strike, follow]
