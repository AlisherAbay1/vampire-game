class_name ProjectileDelivery
extends AbilityDelivery
## Снаряды из руки: один или веер, со взрывом, пробиванием или самонаведением.

## Сколько осколков разлетается, когда снаряды вырываются из другой силы.
const MIN_SHARDS := 6
const MAX_SHARDS := 12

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
	var fuse := LandingFuse.new(self, context, count)
	if not context.is_aimed():
		_scatter(context, fuse)
		return
	if interval > 0.0:
		context.repeat(count, interval, _launch.bind(context, fuse))
		return
	for i in count:
		_launch(i, context, fuse)


func landings() -> int:
	return 2


## Из чужой точки снаряды разлетаются кольцом, как осколки.
func _scatter(context: CastContext, fuse: LandingFuse) -> void:
	var amount := clampi(count, MIN_SHARDS, MAX_SHARDS)
	var share := minf(float(count) / amount, 1.0)
	for i in amount:
		var dir := Vector3.FORWARD.rotated(Vector3.UP, TAU * i / amount)
		var from := context.hand() + dir * (0.8 + size)
		_send(from, (dir + Vector3.UP * 0.05).normalized(), context, fuse, share)


func _launch(index: int, context: CastContext, fuse: LandingFuse) -> void:
	var line := context.launch_line(size * 1.5)
	var dir := line[1]
	if count > 1 and spread_degrees > 0.0:
		# Первый летит точно в прицел, остальные расходятся в стороны: 0, 1, -1, 2, -2...
		var side := ceilf(index * 0.5) * (1.0 if index % 2 else -1.0)
		dir = dir.rotated(Vector3.UP, deg_to_rad(spread_degrees) / (count - 1) * side)
	_send(line[0], dir, context, fuse)


func _send(
	from: Vector3, dir: Vector3, context: CastContext, fuse: LandingFuse, share := 1.0
) -> void:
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
	projectile.bursts_at_end = fuse.is_loaded()
	projectile.impact = func(point: Vector3, collider: Object) -> void:
		_on_impact(point, collider, context, share)
		fuse.fire(point)
	projectile.launch(context.world(), from)


func _on_impact(point: Vector3, collider: Object, context: CastContext, share: float) -> void:
	if blast_radius > 0.0:
		for enemy in Targeting.in_radius(context.tree(), point, blast_radius):
			_hit(enemy, point, context, share)
	elif collider is Enemy:
		_hit(collider, point, context, share)


func _hit(enemy: Enemy, point: Vector3, context: CastContext, share: float) -> void:
	context.strike(enemy, damage_share * share, (enemy.center() - point).normalized() * push)


func family() -> Family:
	return Family.SHOT


func strikes() -> float:
	return count * damage_share


func shortened() -> AbilityDelivery:
	var copy: ProjectileDelivery = super()
	copy.count = mini(copy.count, 5)
	copy.interval = 0.0
	return copy


## Летящий полумесяц: так выглядит с последним ударом серии рывок, оружие или облик.
static func crescent() -> ProjectileDelivery:
	var blade := ProjectileDelivery.new()
	blade.shape = Projectile.Shape.BLADE
	blade.size = 1.3
	blade.speed = 28.0
	blade.lifetime = 0.8
	blade.pierce = true
	return blade


func _grow(factor: float) -> void:
	count = ceili(count * factor)
	size *= factor
	blast_radius *= factor
	spread_degrees = maxf(spread_degrees, 10.0) * factor
