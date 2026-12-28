class_name SpiralAttack
extends ProjectileAttack
## Спираль: враг кружит, а снаряды расходятся от него закрученными рукавами.
## Стоять нельзя, надо бежать вместе с просветом. count: сколько рукавов.

@export var duration := 3.6
@export var step := 0.16
## Оборотов в секунду.
@export var turns := 0.22


func needs_sight() -> bool:
	return false


func aftermath() -> float:
	return duration


func strike(enemy: Enemy) -> void:
	var side := 1.0 if randf() < 0.5 else -1.0
	var start := randf() * TAU
	var burst := enemy.create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	for i in int(duration / step):
		burst.tween_callback(_release.bind(enemy, start + TAU * turns * step * i * side))
		burst.tween_interval(step)


func _release(enemy: Enemy, angle: float) -> void:
	if not enemy.is_vulnerable() or enemy.can_be_absorbed() or not is_instance_valid(enemy.target):
		return
	var from := _knee_high(enemy)
	for arm in count:
		var dir := Vector3.FORWARD.rotated(Vector3.UP, angle + TAU * arm / count)
		_launch(enemy, from + dir * (enemy.data.radius + 0.3), dir)
