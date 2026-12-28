class_name Springboard
extends Area3D
## Подбрасывает вампира, упавшего сверху: шляпка гриба, батут, выдох пара.

const SQUASH := 0.55

var _launch := 20.0
var _cap: Node3D


## cap: то, что прогибается под ногами. at: верх шляпки.
static func create(at: Vector3, radius: float, launch: float, cap: Node3D) -> Springboard:
	var board := Springboard.new()
	board._launch = launch
	board._cap = cap
	var shape := CylinderShape3D.new()
	shape.radius = radius
	shape.height = 0.7
	var collision := CollisionShape3D.new()
	collision.shape = shape
	board.add_child(collision)
	board.position = at + Vector3.UP * 0.2
	board.collision_layer = 0
	board.collision_mask = Layers.PLAYER
	return board


func _physics_process(_delta: float) -> void:
	for body in get_overlapping_bodies():
		var player := body as Player
		if player.velocity.y <= 0.5:
			_throw(player)


func _throw(player: Player) -> void:
	player.velocity.y = _launch
	player.motor.refresh_air()
	Sound.play(&"bounce", global_position)
	Fx.dust(get_parent(), global_position, 1.6, Color(0.7, 0.9, 0.85))
	var tween := create_tween()
	tween.tween_property(_cap, "scale:y", SQUASH, 0.06)
	tween.tween_property(_cap, "scale:y", 1.0, 0.6).set_trans(Tween.TRANS_ELASTIC).set_ease(
		Tween.EASE_OUT
	)
