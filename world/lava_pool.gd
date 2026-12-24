class_name LavaPool
extends Area3D
## Лава: пока игрок стоит в ней, она его жжёт. Врагам преисподней она не вредит.

const DAMAGE := 9.0
const TICK := 0.5

var _tick_left := 0.0


static func create(center: Vector3, half: float) -> LavaPool:
	var pool := LavaPool.new()
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(half * 2, 0.5, half * 2)
	collision.shape = shape
	pool.add_child(collision)
	pool.position = center + Vector3.UP * 0.25
	pool.collision_layer = 0
	pool.collision_mask = Layers.PLAYER
	return pool


func _physics_process(delta: float) -> void:
	_tick_left -= delta
	if _tick_left > 0.0:
		return
	for body in get_overlapping_bodies():
		_tick_left = TICK
		(body as Player).take_hit(Hit.new(DAMAGE))
		Fx.splash(get_parent(), body.global_position, HellProps.FIRE, 18)
