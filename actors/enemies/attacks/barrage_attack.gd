class_name BarrageAttack
extends EnemyAttack
## Удары гонятся за жертвой: круг за кругом ложатся туда, где она окажется.
## Спасает только движение с переменой направления.

@export var count := 10
@export var interval := 0.28
@export var radius := 2.4
@export var delay := 0.75
## Насколько удары опережают бегущего: 1 значит точно в его путь.
@export var lead := 0.6
@export var look := Hazard.Look.LIGHTNING


func sound() -> StringName:
	return &"cast_magic"


func reaches_roofs() -> bool:
	return true


func needs_sight() -> bool:
	return false


func strike(enemy: Enemy) -> void:
	var plan := enemy.create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	for i in count:
		plan.tween_callback(_drop.bind(enemy))
		plan.tween_interval(interval)


func _drop(enemy: Enemy) -> void:
	if not enemy.is_vulnerable() or not is_instance_valid(enemy.target):
		return
	var path := enemy.target.velocity * delay * lead
	path.y = 0.0
	var hazard := Hazard.new()
	hazard.radius = radius
	hazard.delay = delay
	hazard.color = enemy.data.color
	hazard.look = look
	hazard.hit = hit(enemy)
	hazard.against_monsters = enemy.allegiance.fights_monsters()
	hazard.place(enemy.get_parent(), enemy.target.global_position + path)
