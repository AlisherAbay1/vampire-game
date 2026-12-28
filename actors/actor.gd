class_name Actor
extends CharacterBody3D
## Тот, кого можно ударить: вампир, враг или воскрешённый слуга.


func take_hit(_hit: Hit) -> void:
	pass


func is_dead() -> bool:
	return false


## Куда целиться.
func center() -> Vector3:
	return global_position


## Насколько видимое тело отстаёт от настоящего между шагами физики.
func visual_lag() -> Vector3:
	return Vector3.ZERO


## Насколько тело шире человеческого: на столько ближе его край.
func girth() -> float:
	return 0.0
