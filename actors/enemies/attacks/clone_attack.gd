class_name CloneAttack
extends EnemyAttack
## Двойники: рядом с врагом встают его призраки. Бьют они слабо и рассыпаются от одной раны,
## но надо понять, кто из них настоящий: сам враг меняется местом с одним из них.

const PLACE_TRIES := 6

@export var count := 2
@export var scatter := 4.5
## Во сколько раз призраки бьют слабее.
@export var share := 0.35
## Призраки сами тают через столько секунд.
@export var lifetime := 9.0


func is_harmful() -> bool:
	return false


func suits_thralls() -> bool:
	return false


func needs_sight() -> bool:
	return false


func sound() -> StringName:
	return &"cast_magic"


func strike(enemy: Enemy) -> void:
	var phantoms: Array[Enemy] = []
	for i in count:
		var at := _place_near(enemy)
		phantoms.append(enemy.spawner.spawn_phantom(enemy.data, at, enemy.might * share, lifetime))
	var here := enemy.global_position
	enemy.global_position = phantoms[0].global_position
	phantoms[0].global_position = here
	for body: Enemy in phantoms + [enemy]:
		Fx.burst(enemy.get_parent(), body.center(), enemy.data.color, 1.2 + enemy.data.radius)


## Точка рядом, куда можно дойти напрямик.
func _place_near(enemy: Enemy) -> Vector3:
	var world := enemy.get_world_3d()
	var from := enemy.center()
	for i in PLACE_TRIES:
		var out := Vector3.FORWARD.rotated(Vector3.UP, randf() * TAU) * scatter
		if Targeting.is_clear(world, from, from + out * 1.2):
			return Surface.below(world, enemy.global_position + out + Vector3.UP) + Vector3.UP * 0.1
	return enemy.global_position
