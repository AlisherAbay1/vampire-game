class_name RiftAttack
extends EnemyAttack
## Разлом бежит по земле к жертве и дальше: шипы, стебли или взрывы встают один за другим.

@export var steps := 7
@export var step_length := 2.4
@export var radius := 1.5
## Пауза перед первым ударом и между соседними.
@export var delay := 0.35
@export var step_delay := 0.09
## Несколько разломов расходятся веером.
@export var rays := 1
@export var spread_degrees := 50.0
@export var look := Hazard.Look.SPIKES


func sound() -> StringName:
	return &"earth"


func strike(enemy: Enemy) -> void:
	var aim := enemy.senses.to_target().normalized()
	for ray in rays:
		var share := 0.0 if rays < 2 else float(ray) / (rays - 1) - 0.5
		var dir := aim.rotated(Vector3.UP, deg_to_rad(spread_degrees) * share)
		for i in steps:
			var hazard := Hazard.new()
			hazard.radius = radius
			hazard.delay = delay + i * step_delay
			hazard.color = enemy.data.color
			hazard.look = look
			hazard.hit = hit(enemy)
			hazard.against_monsters = enemy.allegiance.fights_monsters()
			var away := enemy.data.radius + step_length * (i + 0.5)
			hazard.place(enemy.get_parent(), enemy.global_position + dir * away + Vector3.UP)
