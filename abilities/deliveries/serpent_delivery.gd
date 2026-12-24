class_name SerpentDelivery
extends AbilityDelivery
## Дракон из стихии: летит, извиваясь, сам ищет врагов и проходит их насквозь.

@export var count := 1
@export var speed := 19.0
@export var size := 1.1
@export var lifetime := 4.0
@export var blast_radius := 5.0


func cast(context: CastContext) -> void:
	for i in count:
		var serpent := Serpent.new()
		var turn := (i - (count - 1) * 0.5) * 0.5
		var dir := (context.aim_point() - context.hand()).normalized()
		serpent.velocity = dir.rotated(Vector3.UP, turn) * speed
		serpent.size = size
		serpent.lifetime = lifetime
		serpent.color = context.color()
		serpent.accent = context.accent()
		serpent.on_touch = func(enemy: Enemy) -> void:
			context.strike(enemy, 1.0, serpent.velocity.normalized() * 8.0)
		serpent.on_burst = func(point: Vector3) -> void:
			context.strike_area(point, blast_radius, 1.0, 10.0)
		serpent.position = context.hand() + dir * 1.5
		context.world().add_child(serpent)


func _grow(factor: float) -> void:
	size *= factor
	blast_radius *= factor
	lifetime *= factor
