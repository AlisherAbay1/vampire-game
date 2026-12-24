class_name ProjectileAttack
extends EnemyAttack
## Выстрел: один снаряд, веер или кольцо во все стороны.

@export var count := 1
@export var spread_degrees := 0.0
@export var speed := 13.0
@export var size := 0.22
@export var ring := false
@export var shape := Projectile.Shape.ORB


func strike(enemy: Enemy) -> void:
	var height := 1.1 if ring else enemy.data.height * 0.62
	var from := enemy.global_position + Vector3.UP * height
	var aim := (enemy.target.global_position + Vector3.UP * 1.2 - from).normalized()
	for i in count:
		var dir := aim
		if ring:
			dir = Vector3.FORWARD.rotated(Vector3.UP, TAU * i / count)
		elif count > 1:
			var share := float(i) / (count - 1) - 0.5
			dir = aim.rotated(Vector3.UP, deg_to_rad(spread_degrees) * share)
		_launch(enemy, from + dir * (enemy.data.radius + 0.3), dir)


func _launch(enemy: Enemy, from: Vector3, dir: Vector3) -> void:
	var projectile := Projectile.new()
	projectile.velocity = dir * speed
	projectile.color = enemy.data.color
	projectile.size = size
	projectile.shape = shape
	projectile.target_mask = Layers.PLAYER
	var blow := Hit.new(damage, Vector3.ZERO, enemy.global_position).with_statuses(statuses)
	projectile.impact = func(_point: Vector3, collider: Object) -> void:
		if collider is Player:
			collider.take_hit(blow)
	projectile.launch(enemy.get_parent(), from)
