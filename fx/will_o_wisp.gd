class_name WillOWisp
extends Node3D
## Блуждающий огонёк: горит на месте, манит столбом света и сам тянется к тому, кто подошёл.

const SIZE := 0.9
const BEAM_HEIGHT := 26.0
## С такого расстояния огонёк летит навстречу, и с такой скоростью.
const PULL_REACH := 7.0
const PULL_SPEED := 9.0
const BOB := 0.25

var _prey: Node3D
var _ball: MeshInstance3D
var _time := 0.0


static func create(prey: Node3D, color: Color) -> WillOWisp:
	var wisp := WillOWisp.new()
	wisp._prey = prey
	var fire := FxMaterials.two_color(FxMaterials.FIREBALL, color, color.lightened(0.6), 2.0)
	wisp._ball = Fx.part(wisp, FxMaterials.ball(), fire)
	wisp._ball.scale = Vector3.ONE * SIZE
	wisp.add_child(SealLook.beam(color, 0.35, BEAM_HEIGHT))
	var sparkle := Puffs.trail(FxMaterials.puff_mesh(0.3, Color(color, 0.9), 1.8), 14, 0.9, 0.4)
	sparkle.gravity = Vector3.UP * 1.5
	wisp.add_child(sparkle)
	return wisp


func _physics_process(delta: float) -> void:
	_time += delta
	_ball.position.y = sin(_time * 3.0) * BOB
	var to := _prey.global_position + Vector3.UP - global_position
	if to.length() < PULL_REACH:
		global_position += to.limit_length(PULL_SPEED * delta)


func is_caught(reach: float) -> bool:
	return global_position.distance_to(_prey.global_position + Vector3.UP) < reach
