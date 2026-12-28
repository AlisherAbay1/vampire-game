class_name DrillTechnique
extends Technique
## Бур: двулуние встаёт поперёк взгляда, раскручивается колесом и вгрызается во всё на пути.
## В теле жертвы вязнет и потому успевает разрезать её много раз.

const MODEL := preload("res://assets/models/moonscythe.glb")
const LENGTH := 0.95
const SPEED := 22.0
const STUCK_SPEED := 4.0
const SPIN := 26.0
const DEPTH := 1.3
const PASS := 0.16

var _way := Vector3.FORWARD
var _flown := 0.0
var _speed := SPEED
var _hub: Node3D


func _begin() -> void:
	var line := context.launch_line(1.8)
	global_position = line[0]
	_way = (context.aim_point(spec.reach) - line[0]).normalized()
	if _way.length() < 0.5:
		_way = context.forward()
	# Ось вращения смотрит вдоль полёта.
	basis = Basis(Quaternion(Vector3.UP, _way))
	_hub = rotor(MODEL, LENGTH)
	_hub.scale = Vector3.ONE * spec.size
	lamp(self)


func _process(delta: float) -> void:
	super(delta)
	_hub.rotate_object_local(Vector3.UP, -SPIN * delta)


func _work(delta: float) -> void:
	var is_biting := false
	for enemy in foes(global_position, spec.size + 0.4):
		if absf((enemy.center() - global_position).dot(_way)) > DEPTH:
			continue
		is_biting = true
		if graze(enemy, 1.0, Vector3.ZERO, PASS):
			spark(enemy.center(), 0.9, int(age * 11.0))
	_speed = move_toward(_speed, STUCK_SPEED if is_biting else SPEED, delta * 160.0)
	var next := global_position + _way * _speed * delta
	_flown += _speed * delta
	if _flown > spec.reach or is_walled(global_position, next):
		_finish()
		queue_free()
		return
	global_position = next


func _finish() -> void:
	burst(global_position, spec.size)
	for i in 2:
		Slash.arc(
			world(), global_position, _hub.global_basis.orthonormalized(), color_of(i), spec.size
		)
	EventBus.impact.emit(global_position, 0.5)
	hit_area(global_position, spec.size * 1.2, 1.0, 8.0)
