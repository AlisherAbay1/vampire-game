class_name SkewerTechnique
extends Technique
## Прокол: копьё летит, нанизывает всех на пути, тащит за собой и пригвождает к месту, где встало.
## Через миг из него вырываются лучи.

const MODEL := preload("res://assets/models/spear.glb")
const SPEED := 34.0
const HOLD := 0.4
const WIDTH := 1.0
const RAYS := 9

var _way := Vector3.FORWARD
var _start := Vector3.ZERO
var _spear: Node3D
var _caught: Array[Enemy] = []
var _stuck_at := -1.0


func _begin() -> void:
	var line := context.launch_line(1.2)
	_start = line[0]
	global_position = _start
	_way = (context.aim_point(spec.reach) - _start).normalized()
	if _way.length() < 0.5:
		_way = context.forward()
	_spear = take(MODEL)
	_point()
	add_child(Ribbon.create(self, color(), 0.35))
	lamp(self)


func _work(delta: float) -> void:
	_caught = alive(_caught)
	if _stuck_at >= 0.0:
		# Пригвождённых держит на месте.
		for enemy in _caught:
			enemy.mover.push((global_position - enemy.global_position).limit_length(1.0) * 4.0)
		if age - _stuck_at > HOLD:
			_erupt()
		return
	var next := global_position + _way * SPEED * delta
	if is_walled(global_position, next) or _start.distance_to(next) > spec.reach:
		_stick()
		return
	for enemy in foes(global_position, WIDTH + SPEED * delta):
		if enemy not in _caught:
			_caught.append(enemy)
			hit(enemy)
			Fx.sparks(world(), enemy.center(), color_of(_caught.size()), 1.0)
	for enemy in _caught:
		enemy.mover.push(_way * SPEED * 0.7)
	global_position = next
	_point()


func _stick() -> void:
	_stuck_at = age
	# Весь путь копья остаётся в воздухе двойным росчерком.
	for i in 2:
		var beside := Vector3.UP * 0.1 * i
		SpellFx.streak(world(), _start + beside, global_position, color_of(i), 0.14, 0.45)
	spark(global_position, 1.2, 0)
	EventBus.impact.emit(global_position, 0.45)


func _erupt() -> void:
	burst(global_position, spec.size)
	for i in RAYS:
		var turn := TAU * i / RAYS
		var ray := Vector3(cos(turn), randf_range(0.1, 0.9), sin(turn)).normalized()
		var end := global_position + ray * spec.size
		SpellFx.streak(world(), global_position, end, color_of(i), 0.12, 0.35)
	EventBus.impact.emit(global_position, 0.6)
	hit_area(global_position, spec.size, 1.5, 9.0)
	queue_free()


func _finish() -> void:
	_erupt()


func _point() -> void:
	var face := Vector3.RIGHT if absf(_way.y) > 0.95 else Vector3.UP
	aim(_spear, global_position, _way, face, spec.size * 0.75)
