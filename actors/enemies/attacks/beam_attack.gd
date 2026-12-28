class_name BeamAttack
extends EnemyAttack
## Луч, который медленно догоняет жертву: от него можно убежать.

@export var duration := 1.6
@export var width := 0.4
@export var reach := 30.0
@export var tick := 0.25
## Скорость, с которой точка прицела ползёт за жертвой.
@export var tracking := 4.5


func sound() -> StringName:
	return &"fire"


func prepare(enemy: Enemy) -> void:
	Fx.burst(enemy.get_parent(), _muzzle(enemy), enemy.data.color, 1.0)


func strike(enemy: Enemy) -> void:
	var aim := _aim_at(enemy)
	var beam := Beam.new()
	beam.duration = duration
	beam.width = width
	beam.tick = tick
	beam.color = enemy.data.color
	beam.matter = enemy.data.matter()
	beam.source = func(_time: float) -> PackedVector3Array:
		if not enemy.is_alive() or enemy.can_be_absorbed():
			return []
		aim = aim.move_toward(_aim_at(enemy), tracking * enemy.get_physics_process_delta_time())
		var from := _muzzle(enemy)
		return [from, from + (aim - from).normalized() * reach]
	beam.on_tick = func(from: Vector3, to: Vector3) -> void:
		var chest := enemy.senses.target_point()
		if (
			Geometry3D.get_closest_point_to_segment(chest, from, to).distance_to(chest)
			< width + 0.5 + enemy.target.girth()
		):
			enemy.target.take_hit(hit(enemy))
	# Луч живёт на самом враге и исчезает вместе с ним.
	enemy.add_child(beam)


func _muzzle(enemy: Enemy) -> Vector3:
	var forward := -enemy.model.global_basis.z
	return (
		enemy.global_position + Vector3.UP * enemy.data.height * 0.6 + forward * enemy.data.radius
	)


func _aim_at(enemy: Enemy) -> Vector3:
	return enemy.senses.target_point()
