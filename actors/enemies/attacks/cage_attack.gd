class_name CageAttack
extends EnemyAttack
## Клетка: снаряды повисают кольцом вокруг жертвы, а потом разом летят к ней.
## Уйти можно в прыжке или рывком между ними, пока они висят.

@export var count := 12
@export var distance := 8.0
## Сколько секунд снаряды висят.
@export var hang := 0.9
@export var speed := 17.0
@export var size := 0.3
@export var shape := Projectile.Shape.BLADE
## Колец подряд, каждое следующее повёрнуто в промежутки прошлого.
@export var rings := 1
@export var ring_gap := 0.7


func sound() -> StringName:
	return &"cast_blade"


func reaches_roofs() -> bool:
	return true


func strike(enemy: Enemy) -> void:
	var plan := enemy.create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	for ring in rings:
		plan.tween_callback(_surround.bind(enemy, ring))
		plan.tween_interval(ring_gap)


func _surround(enemy: Enemy, ring: int) -> void:
	if not enemy.is_vulnerable() or not is_instance_valid(enemy.target):
		return
	var center := enemy.senses.target_point()
	for i in count:
		var out := Vector3.FORWARD.rotated(Vector3.UP, TAU * (i + ring * 0.5) / count)
		_hang(enemy, center + out * distance, -out)


func _hang(enemy: Enemy, at: Vector3, dir: Vector3) -> void:
	var projectile := Projectile.new()
	# Едва заметно ползёт, чтобы остриё сразу смотрело внутрь.
	projectile.velocity = dir * 0.2
	projectile.color = enemy.data.color
	projectile.accent = enemy.data.second_color()
	projectile.size = size
	projectile.shape = shape
	projectile.lifetime = hang + distance * 1.6 / speed
	projectile.target_mask = enemy.allegiance.foe_mask()
	var blow := hit(enemy)
	projectile.impact = func(_point: Vector3, collider: Object) -> void:
		if collider is Actor:
			collider.take_hit(blow)
	projectile.launch(enemy.get_parent(), at)
	var release := projectile.create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	release.tween_interval(hang)
	release.tween_property(projectile, "velocity", dir * speed, 0.12)
