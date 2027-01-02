class_name PoolAttack
extends EnemyAttack
## Бросает склянку, и на земле остаётся лужа: стоять в ней нельзя, пока не высохнет.

@export var flight_time := 0.9
@export var radius := 3.0
@export var duration := 5.0
@export var tick := 0.5
@export var look := Zone.Look.MIST
@export var accent := Color(0.6, 1.0, 0.2)
## Лужи вокруг первой.
@export var count := 1
@export var scatter := 5.0


func sound() -> StringName:
	return &"cast_magic"


func reaches_roofs() -> bool:
	return true


func needs_sight() -> bool:
	return false


func strike(enemy: Enemy) -> void:
	var ahead := enemy.senses.target_shift(flight_time)
	for i in count:
		var angle := TAU * i / maxi(count - 1, 1)
		var offset := Vector3.ZERO if i == 0 else Vector3(cos(angle), 0, sin(angle)) * scatter
		_throw(enemy, enemy.target.global_position + ahead + offset)


func _throw(enemy: Enemy, to: Vector3) -> void:
	var from := enemy.global_position + Vector3.UP * enemy.data.height * 0.8
	var flask := Projectile.new()
	flask.color = accent
	flask.size = 0.25
	flask.gravity = EnemyMover.GRAVITY
	flask.lifetime = flight_time
	flask.velocity = (to - from) / flight_time + Vector3.UP * flask.gravity * flight_time * 0.5
	flask.impact = func(_point: Vector3, _collider: Object) -> void: pass
	flask.launch(enemy.get_parent(), from)
	var pour := flask.create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	var blow := hit(enemy)
	var world := enemy.get_parent()
	var monsters := enemy.allegiance.fights_monsters()
	# Лужа разливается в срок, даже если склянка разбилась о стену раньше.
	pour.bind_node(world)
	pour.tween_interval(flight_time)
	pour.tween_callback(_pour.bind(world, to, blow, monsters))


func _pour(world: Node, at: Vector3, blow: Hit, monsters: bool) -> void:
	var zone := Zone.new()
	zone.radius = radius
	zone.duration = duration
	zone.tick = tick
	zone.color = accent
	zone.accent = accent.lightened(0.4)
	zone.look = look
	zone.on_tick = func(center: Vector3) -> void:
		for victim in Targeting.victims(world.get_tree(), monsters):
			var gap := victim.global_position - center
			var away := Vector2(gap.x, gap.z).length() - victim.girth()
			if away <= radius and absf(gap.y) < 2.0:
				blow.source = center
				victim.take_hit(blow)
	zone.place(world, at + Vector3.UP * 0.5)
