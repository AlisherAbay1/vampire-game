class_name SweepAttack
extends EnemyAttack
## Лучи расходятся от врага крестом и кружат, как лопасти. Низкие можно перепрыгнуть,
## а вплотную к врагу легко обогнать.

@export var rays := 3
@export var reach := 18.0
@export var duration := 4.0
## Оборотов в секунду.
@export var turns := 0.16
@export var width := 0.35
@export var tick := 0.2
## Высота луча над землёй.
@export var height := 0.6


func sound() -> StringName:
	return &"fire"


func strike(enemy: Enemy) -> void:
	var side := 1.0 if randf() < 0.5 else -1.0
	var aim := enemy.senses.to_target().normalized()
	for i in rays:
		# Середина промежутка смотрит на жертву: у неё есть миг, чтобы понять, куда бежать.
		_spin(enemy, aim.rotated(Vector3.UP, TAU * (i + 0.5) / rays), side)


func _spin(enemy: Enemy, start: Vector3, side: float) -> void:
	var began := Engine.get_physics_frames()
	var beam := Beam.new()
	beam.duration = duration
	beam.width = width
	beam.tick = tick
	beam.color = enemy.data.color
	beam.accent = enemy.data.color.lightened(0.5)
	beam.matter = enemy.data.matter()
	beam.source = func() -> PackedVector3Array:
		if not enemy.is_vulnerable():
			return []
		var time := (Engine.get_physics_frames() - began) / float(Engine.physics_ticks_per_second)
		var dir := start.rotated(Vector3.UP, TAU * turns * time * side)
		var from := enemy.global_position + Vector3.UP * height + dir * enemy.data.radius
		return [from, from + dir * reach]
	beam.on_tick = func(from: Vector3, to: Vector3) -> void:
		var victim := enemy.target
		var feet := victim.global_position + Vector3.UP * 0.3
		var gap := Geometry3D.get_closest_point_to_segment(feet, from, to).distance_to(feet)
		if gap < width + 0.45 + victim.girth():
			victim.take_hit(hit(enemy))
	enemy.add_child(beam)
