class_name Streams
extends Node3D
## Сгусток крови или душа: вылетает из жертвы по дуге и впитывается в вампира.

const RIBBON := 0.16

var _from := Vector3.ZERO
var _bend := Vector3.ZERO
var _target: Node3D
var _time := 0.0
var _flight := 0.6


static func blood(parent: Node, from: Vector3, target: Node3D, color: Color, foam: Color) -> void:
	for i in 2:
		var stream := _launch(parent, from, target, randf_range(0.4, 0.6))
		var drop := Fx.prop(
			stream, FxMaterials.pebble(), FxMaterials.water(color, foam, 0.0, 0.0), from
		)
		drop.scale = Vector3(0.24, 0.24, 0.5)
		stream.add_child(Puffs.trail(FxShapes.drop(color), 10, 0.35, 0.12))
		parent.add_child(Ribbon.create(stream, color, RIBBON, 0.6))


static func soul(parent: Node, from: Vector3, target: Node3D, color: Color, accent: Color) -> void:
	var stream := _launch(parent, from, target, randf_range(0.7, 1.0))
	var skull := Fx.prop(stream, ProjectileLook.skull(0.2, color), null, from)
	skull.scale = Vector3.ONE
	stream.add_child(Puffs.trail(Puffs.flame_mesh(0.42, color, accent, 1.2), 12, 0.5))


static func _launch(parent: Node, from: Vector3, target: Node3D, time: float) -> Streams:
	var stream := Streams.new()
	stream._from = from
	stream._target = target
	stream._flight = time
	stream._bend = Vector3(randf_range(-2.5, 2.5), randf_range(1.0, 3.0), randf_range(-2.5, 2.5))
	parent.add_child(stream)
	stream.global_position = from
	return stream


func _physics_process(delta: float) -> void:
	_time += delta
	if _time >= _flight or not is_instance_valid(_target):
		queue_free()
		return
	var share := ease(_time / _flight, 1.8)
	var end := _target.global_position + Vector3.UP * 0.9
	var next := _from.lerp(end, share) + _bend * sin(share * PI) * 0.7
	if next.distance_to(global_position) > 0.01:
		var way := next - global_position
		if absf(way.normalized().y) < 0.98:
			look_at(next)
	global_position = next
