class_name DashTrail
extends Node3D
## След рывка: молнии вдоль пути либо полосы разорванного воздуха.

const STEP := 0.05

var width := 1.5
var time := 0.2
var paint: AbilityData

var _body: Node3D
var _last := Vector3.ZERO
var _left := 0.0


static func follow(body: Node3D, ability: AbilityData, wide: float, seconds: float) -> void:
	var trail := DashTrail.new()
	trail.width = wide
	trail.time = seconds
	trail.paint = ability
	trail._body = body
	trail._last = body.global_position
	body.get_parent().add_child(trail)
	trail._start()


func _start() -> void:
	var at := _last + Vector3.UP
	Blast.play(get_parent(), at, Matter.of(paint), paint.color, paint.second_color(), 1.1)
	if Matter.of(paint) == Matter.Kind.LIGHTNING:
		NovaFx.ground_mark(get_parent(), _last, paint.color, 1.8, 1.2, 0.0)


func _physics_process(delta: float) -> void:
	time -= delta
	_left -= delta
	if _left <= 0.0 or time <= 0.0:
		_left = STEP
		_draw()
	if time <= 0.0:
		queue_free()


func _draw() -> void:
	var here := _body.global_position
	if here.distance_to(_last) < 0.3:
		return
	var way := (here - _last).normalized()
	var side := way.cross(Vector3.UP).normalized()
	var ahead := here + way * 3.0
	for i in 3:
		var shift := side * randf_range(-1, 1) * width + Vector3.UP * randf_range(0.3, 2.3)
		# Прямо перед глазами черта закрыла бы цель.
		if absf(shift.dot(side)) < 0.5:
			shift += side * signf(shift.dot(side)) * 0.6
		if Matter.of(paint) == Matter.Kind.LIGHTNING:
			Lightning.strike(get_parent(), _last + shift, ahead + shift, paint.color, 0.05, 0.3)
		else:
			SpellFx.streak(get_parent(), _last + shift, ahead + shift, paint.color, 0.025, 0.25)
	_last = here
