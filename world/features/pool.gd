class_name Pool
extends Area3D
## Озеро, которое действует на вошедших. Наследники решают, что именно.

const DEPTH := 1.2
const TICK := 0.4

var _tick_left := randf() * TICK


## center: середина озера на уровне берегов.
func spread(center: Vector3, size: Vector2) -> Pool:
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(size.x, DEPTH, size.y)
	collision.shape = shape
	add_child(collision)
	position = center + Vector3.DOWN * DEPTH * 0.5
	collision_layer = 0
	collision_mask = Layers.PLAYER
	return self


func _physics_process(delta: float) -> void:
	_tick_left -= delta
	if _tick_left > 0.0:
		return
	_tick_left = TICK
	for body in get_overlapping_bodies():
		_touch(body as Actor)


func _touch(_actor: Actor) -> void:
	pass
