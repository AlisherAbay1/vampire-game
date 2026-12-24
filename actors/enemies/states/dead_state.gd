class_name DeadState
extends EnemyState
## Падает и исчезает.


func enter(_params: Dictionary) -> void:
	enemy.remove_from_group(&"enemies")
	enemy.remove_from_group(Allegiance.THRALLS)
	enemy.mover.airborne = false
	enemy.collision_layer = 0
	enemy.collision_mask = Layers.WORLD
	enemy.model.fall(0.5).tween_callback(enemy.queue_free)
