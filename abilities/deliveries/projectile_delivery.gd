class_name ProjectileDelivery
extends AbilityDelivery
## Снаряды из руки: один или веер, со взрывом, пробиванием или самонаведением.

@export var count := 1
## Угол всего веера в градусах.
@export var spread_degrees := 0.0
@export var speed := 26.0
@export var size := 0.28
@export var blast_radius := 0.0
@export var pierce := false
@export var homing := 0.0
@export var lifetime := 4.0
@export var damage_share := 1.0
@export var push := 6.0
## Вид снаряда. Шар сам показывает, из чего он сделан.
@export var shape := Projectile.Shape.ORB
## Пауза между снарядами, 0 выпускает все сразу.
@export var interval := 0.0


func cast(context: CastContext) -> void:
	if interval > 0.0:
		context.repeat(count, interval, _launch.bind(context))
		return
	for i in count:
		_launch(i, context)


func _launch(index: int, context: CastContext) -> void:
	var line := context.launch_line(size * 1.5)
	var dir := line[1]
	if count > 1 and spread_degrees > 0.0:
		var share := float(index) / (count - 1) - 0.5
		dir = dir.rotated(Vector3.UP, deg_to_rad(spread_degrees) * share)
	var projectile := Projectile.new()
	projectile.velocity = dir * speed
	projectile.color = context.color()
	projectile.accent = context.accent()
	projectile.size = size
	projectile.shape = shape
	projectile.matter = Matter.of(context.paint)
	projectile.pierce = pierce
	projectile.homing = homing
	projectile.lifetime = lifetime
	projectile.blast_radius = blast_radius
	projectile.target_mask = Layers.ENEMIES
	projectile.impact = _on_impact.bind(context)
	projectile.launch(context.world(), line[0])


func _on_impact(point: Vector3, collider: Object, context: CastContext) -> void:
	if blast_radius > 0.0:
		for enemy in Targeting.in_radius(context.tree(), point, blast_radius):
			_hit(enemy, point, context)
	elif collider is Enemy:
		_hit(collider, point, context)


func _hit(enemy: Enemy, point: Vector3, context: CastContext) -> void:
	context.strike(enemy, damage_share, (enemy.center() - point).normalized() * push)


func _grow(factor: float) -> void:
	count = ceili(count * factor)
	size *= factor
	blast_radius *= factor
	spread_degrees = maxf(spread_degrees, 10.0) * factor
