class_name LeapAttack
extends EnemyAttack
## Прыжок к игроку с ударом при приземлении.

@export var flight_time := 0.9
@export var landing_radius := 3.6


func sound() -> StringName:
	return &"dash"


func reaches_roofs() -> bool:
	return true


func needs_sight() -> bool:
	return false


func strike(enemy: Enemy) -> void:
	enemy.states.transition(&"Leap", {"attack": self})
