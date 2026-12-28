class_name Volley
extends Node3D
## Снаряды, которые творение само пускает в выбранных врагов. Летят по дуге и не промахиваются,
## но если жертва погибла раньше, падают там, где она стояла.

const LOB := 0.12


class Shot:
	var body: Node3D
	var prey: Enemy
	var from := Vector3.ZERO
	var goal := Vector3.ZERO
	var share := 0.0
	var index := 0


var speed := 24.0
## on_land(prey: Enemy, point: Vector3, index: int). prey бывает null, если жертвы уже нет.
var on_land: Callable

var _shots: Array[Shot] = []


func _init() -> void:
	top_level = true


func count() -> int:
	return _shots.size()


func launch(body: Node3D, from: Vector3, prey: Enemy, index := 0) -> void:
	var shot := Shot.new()
	shot.body = body
	shot.prey = prey
	shot.from = from
	shot.goal = prey.center()
	shot.index = index
	add_child(body)
	body.global_position = from
	_shots.append(shot)


func _physics_process(delta: float) -> void:
	for shot in _shots.duplicate():
		if is_instance_valid(shot.prey):
			shot.goal = shot.prey.center()
		var length := maxf(shot.from.distance_to(shot.goal), 0.5)
		shot.share += speed * delta / length
		if shot.share < 1.0:
			_fly(shot, length)
			continue
		_shots.erase(shot)
		shot.body.queue_free()
		on_land.call(shot.prey if is_instance_valid(shot.prey) else null, shot.goal, shot.index)


func _fly(shot: Shot, length: float) -> void:
	var arc := Vector3.UP * sin(shot.share * PI) * length * LOB
	var next := shot.from.lerp(shot.goal, shot.share) + arc
	var way := next - shot.body.global_position
	if way.length() > 0.02 and absf(way.normalized().y) < 0.98:
		shot.body.look_at(next)
	shot.body.global_position = next
