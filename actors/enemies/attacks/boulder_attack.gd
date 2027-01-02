class_name BoulderAttack
extends EnemyAttack
## Глыба, которая летит по дуге и взрывается: достаёт и за укрытием, и на крыше.

@export var flight_time := 1.2
@export var radius := 3.0
@export var size := 0.6
@export var shape := Projectile.Shape.ROCK
## Что вырывается из места падения.
@export var look := Hazard.Look.BURST


func sound() -> StringName:
	return &"earth"


func reaches_roofs() -> bool:
	return true


func needs_sight() -> bool:
	return false


func strike(enemy: Enemy) -> void:
	var from := enemy.global_position + Vector3.UP * enemy.data.height
	var to := enemy.target.global_position + enemy.senses.target_shift(flight_time)
	var warning := Hazard.new()
	warning.radius = radius
	warning.delay = flight_time
	warning.color = enemy.data.color
	warning.look = look
	warning.hit = hit(enemy)
	warning.against_monsters = enemy.allegiance.fights_monsters()
	warning.place(enemy.get_parent(), to)
	var rock := Projectile.new()
	rock.shape = shape
	rock.size = size
	rock.color = enemy.data.color
	rock.gravity = EnemyMover.GRAVITY
	rock.lifetime = flight_time
	rock.velocity = (to - from) / flight_time + Vector3.UP * rock.gravity * flight_time * 0.5
	rock.impact = func(_point: Vector3, _collider: Object) -> void: pass
	rock.launch(enemy.get_parent(), from)
