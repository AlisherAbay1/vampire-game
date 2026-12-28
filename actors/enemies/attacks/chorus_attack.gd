class_name ChorusAttack
extends EnemyAttack
## Коронный приём: несколько атак накладываются одна на другую.

@export var parts: Array[EnemyAttack] = []
@export var gap := 0.6


func sound() -> StringName:
	return &"boss_roar"


func reaches_roofs() -> bool:
	return parts.any(func(part: EnemyAttack) -> bool: return part.reaches_roofs())


func needs_sight() -> bool:
	return false


func aftermath() -> float:
	return parts.size() * gap


func prepare(enemy: Enemy) -> void:
	var tall := enemy.data.height
	Fx.runes(enemy.get_parent(), enemy.global_position, enemy.data.color, Color.WHITE, tall, windup)
	Fx.pillar(enemy.get_parent(), enemy.global_position, enemy.data.color, Color.WHITE, 1.2, 12.0)


func strike(enemy: Enemy) -> void:
	Fx.shockwave(enemy.get_parent(), enemy.global_position, enemy.data.color, 9.0)
	EventBus.impact.emit(enemy.global_position, 0.8)
	var plan := enemy.create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	for part in parts:
		plan.tween_callback(_perform.bind(enemy, part))
		plan.tween_interval(gap)


func _perform(enemy: Enemy, part: EnemyAttack) -> void:
	if enemy.is_vulnerable() and is_instance_valid(enemy.target):
		part.prepare(enemy)
		part.strike(enemy)
