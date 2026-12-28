class_name WallAttack
extends ProjectileAttack
## Стена снарядов идёт на жертву сплошным рядом, и только в одном месте в ней просвет.
## count: снарядов в ряду, volleys: сколько стен одна за другой.

@export var spacing := 1.5
## Сколько снарядов подряд пропущено.
@export var opening := 3


func aftermath() -> float:
	return volley_gap * (volleys - 1)


func needs_sight() -> bool:
	return false


func _fire(enemy: Enemy, _volley: int) -> void:
	if not enemy.is_vulnerable() or enemy.can_be_absorbed() or not is_instance_valid(enemy.target):
		return
	var way := enemy.senses.to_target().normalized()
	var side := way.cross(Vector3.UP)
	var from := _knee_high(enemy) + way * (enemy.data.radius + 1.0)
	# Просвет рядом с серединой, но не прямо перед жертвой: ей придётся сдвинуться.
	var middle := count / 2.0
	var shift := randf_range(2.0, middle - opening) * (1.0 if randf() < 0.5 else -1.0)
	for i in count:
		if absf(i + 0.5 - middle - shift) > opening * 0.5:
			_launch(enemy, from + side * (i + 0.5 - middle) * spacing, way)
