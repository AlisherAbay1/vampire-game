class_name ProjectileAttack
extends EnemyAttack
## Выстрел: один снаряд, веер или кольцо во все стороны. Можно дать очередью.

@export var count := 1
@export var spread_degrees := 0.0
@export var speed := 13.0
@export var size := 0.22
@export var ring := false
@export var shape := Projectile.Shape.ORB
## Насколько быстро снаряд доворачивает за жертвой, радиан в секунду.
@export var homing := 0.0
## Сколько залпов подряд и пауза между ними.
@export var volleys := 1
@export var volley_gap := 0.18


func sound() -> StringName:
	return &"shot"


func strike(enemy: Enemy) -> void:
	_fire(enemy, 0)
	if volleys < 2:
		return
	var burst := enemy.create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	for i in range(1, volleys):
		burst.tween_interval(volley_gap)
		burst.tween_callback(_fire.bind(enemy, i))


func _fire(enemy: Enemy, volley: int) -> void:
	if not enemy.is_alive() or enemy.can_be_absorbed() or not is_instance_valid(enemy.target):
		return
	var from := enemy.global_position + Vector3.UP * enemy.data.height * 0.62
	if ring:
		from = _knee_high(enemy)
	var aim := (_aim_point(enemy, from) - from).normalized()
	for i in count:
		var dir := aim
		if ring:
			# Следующее кольцо летит в промежутки предыдущего.
			dir = Vector3.FORWARD.rotated(Vector3.UP, TAU * (i + volley * 0.5) / count)
		elif count > 1:
			var share := float(i) / (count - 1) - 0.5
			dir = aim.rotated(Vector3.UP, deg_to_rad(spread_degrees) * share)
		_launch(enemy, from + dir * (enemy.data.radius + 0.3), dir)


## Туда, где жертва будет, когда снаряд долетит. Самонаводящийся довернёт и сам.
func _aim_point(enemy: Enemy, from: Vector3) -> Vector3:
	var at := enemy.senses.target_point()
	if ring or homing > 0.0:
		return at
	return at + enemy.senses.target_shift(from.distance_to(at) / speed)


## Невысоко над землёй, даже если враг парит: иначе кольцо прошло бы над головами.
func _knee_high(enemy: Enemy) -> Vector3:
	return Surface.below(enemy.get_world_3d(), enemy.global_position + Vector3.UP) + Vector3.UP


func _launch(enemy: Enemy, from: Vector3, dir: Vector3) -> void:
	var projectile := Projectile.new()
	projectile.velocity = dir * speed
	projectile.color = enemy.data.color
	projectile.accent = enemy.data.second_color()
	projectile.size = size
	projectile.matter = enemy.data.matter()
	projectile.shape = shape
	projectile.homing = homing
	projectile.prey = enemy.target
	projectile.target_mask = enemy.allegiance.foe_mask()
	var blow := hit(enemy)
	projectile.impact = func(_point: Vector3, collider: Object) -> void:
		if collider is Actor:
			collider.take_hit(blow)
	projectile.launch(enemy.get_parent(), from)
