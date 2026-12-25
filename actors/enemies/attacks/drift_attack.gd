class_name DriftAttack
extends EnemyAttack
## Смерчи, вьюги и воронки ползут от врага к жертве и дальше.

@export var count := 3
@export var spread_degrees := 70.0
@export var speed := 6.0
@export var radius := 2.4
@export var duration := 5.0
@export var tick := 0.4
@export var look := Zone.Look.TORNADO
## Как сильно область тащит жертву к своей середине.
@export var pull := 0.0


func sound() -> StringName:
	return &"wind"


func needs_sight() -> bool:
	return false


func strike(enemy: Enemy) -> void:
	var aim := enemy.senses.to_target().normalized()
	for i in count:
		var share := 0.0 if count < 2 else float(i) / (count - 1) - 0.5
		_release(enemy, aim.rotated(Vector3.UP, deg_to_rad(spread_degrees) * share))


func _release(enemy: Enemy, dir: Vector3) -> void:
	var zone := Zone.new()
	zone.radius = radius
	zone.duration = duration
	zone.tick = tick
	zone.color = enemy.data.color
	zone.accent = enemy.data.color.lightened(0.5)
	zone.look = look
	zone.drift = dir * speed
	var world := enemy.get_parent()
	var monsters := enemy.allegiance.fights_monsters()
	var blow := hit(enemy)
	zone.on_tick = func(center: Vector3) -> void:
		for victim in Targeting.victims(world.get_tree(), monsters):
			var to := center - victim.global_position
			if Vector2(to.x, to.z).length() - victim.girth() > radius or absf(to.y) > 3.0:
				continue
			to.y = 0.0
			blow.source = center
			blow.push = to.normalized() * pull
			victim.take_hit(blow)
	zone.place(world, enemy.global_position + dir * (enemy.data.radius + radius * 0.7) + Vector3.UP)
