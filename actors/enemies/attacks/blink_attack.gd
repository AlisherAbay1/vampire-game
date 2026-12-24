class_name BlinkAttack
extends EnemyAttack
## Исчезает и выходит у жертвы за спиной. Сам не ранит, зато следующий удар уже рядом.

@export var gap := 1.6
## Сколько секунд есть у жертвы, чтобы обернуться.
@export var pause := 0.3


func is_harmful() -> bool:
	return false


func reaches_roofs() -> bool:
	return true


func needs_sight() -> bool:
	return false


func sound() -> StringName:
	return &"dash"


func prepare(enemy: Enemy) -> void:
	var warning := Hazard.new()
	warning.radius = 1.2 + enemy.data.radius
	warning.delay = windup
	warning.color = enemy.data.color
	warning.place(enemy.get_parent(), _exit_point(enemy))


func strike(enemy: Enemy) -> void:
	var parent := enemy.get_parent()
	Fx.burst(parent, enemy.center(), enemy.data.color, 1.2 + enemy.data.radius)
	enemy.global_position = _exit_point(enemy)
	enemy.velocity = Vector3.ZERO
	enemy.face(enemy.senses.to_target(), 1.0)
	enemy.attack_cooldown = pause
	Fx.burst(parent, enemy.center(), enemy.data.color, 1.2 + enemy.data.radius)


## За спиной жертвы, а если там стена, то перед ней.
func _exit_point(enemy: Enemy) -> Vector3:
	var victim := enemy.target
	var world := enemy.get_world_3d()
	var forward := -victim.global_basis.z if victim is Player else -enemy.senses.to_target()
	forward.y = 0.0
	var away := forward.normalized() * (gap + enemy.data.radius)
	for side: float in [-1.0, 1.0]:
		var place := victim.global_position + away * side
		if Targeting.is_clear(world, victim.center(), place + away * side * 0.4 + Vector3.UP):
			return Surface.below(world, place + Vector3.UP) + Vector3.UP * 0.1
	return enemy.global_position
