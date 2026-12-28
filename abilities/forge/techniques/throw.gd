class_name ThrowTechnique
extends Technique
## Бросок: глефа, вращаясь, летит в прицел, пилит всё на месте и возвращается к вампиру.

const MODEL := preload("res://assets/models/glaive.glb")
const LENGTH := 1.36
const OUT_TIME := 0.4
const HANG_TIME := 0.45
const BACK_SPEED := 36.0
const CATCH := 1.6
const SPIN := 24.0
const PASS := 0.22

var _from := Vector3.ZERO
var _goal := Vector3.ZERO
var _hub: Node3D


func _begin() -> void:
	_from = context.launch_line(1.0)[0]
	_goal = _from + (context.aim_point(spec.reach) - _from).limit_length(spec.reach)
	global_position = _from
	_hub = rotor(MODEL, LENGTH)
	_hub.scale = Vector3.ONE * spec.size
	rotation.z = 0.22
	add_child(Ribbon.create(self, accent(), spec.size * 0.25))
	lamp(self)


func _process(delta: float) -> void:
	super(delta)
	_hub.rotate_object_local(Vector3.UP, -SPIN * delta)


func _work(delta: float) -> void:
	if age < OUT_TIME:
		global_position = _from.lerp(_goal, ease(age / OUT_TIME, 0.5))
	elif age > OUT_TIME + HANG_TIME:
		var home := context.hand()
		global_position = global_position.move_toward(home, BACK_SPEED * delta)
		if global_position.distance_to(home) < CATCH:
			Fx.sparks(world(), global_position, accent(), 0.7)
			queue_free()
	for enemy in foes(global_position, spec.size):
		if graze(enemy, 1.0, Vector3.ZERO, PASS):
			spark(enemy.center(), 0.9, int(age * 9.0))
