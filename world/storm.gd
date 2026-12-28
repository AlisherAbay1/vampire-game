class_name Storm
extends DirectionalLight3D
## Гроза: далёкие молнии на миг заливают место светом, гром приходит позже.

const COLOR := Color(0.7, 0.86, 1.0)
const AWAY := 90.0

var _target: Node3D
var _rest := randf_range(4.0, 9.0)
## Сколько секунд до грома, меньше нуля, если он уже прогремел.
var _thunder_in := -1.0


static func create(target: Node3D) -> Storm:
	var storm := Storm.new()
	storm._target = target
	storm.light_color = COLOR
	storm.light_energy = 0.0
	storm.rotation = Vector3(-0.9, 0.7, 0)
	return storm


func _physics_process(delta: float) -> void:
	_rest -= delta
	if _rest <= 0.0:
		strike()
	if _thunder_in >= 0.0:
		_thunder_in -= delta
		if _thunder_in < 0.0:
			Sound.play(&"thunder", Sound.NOWHERE, 1.0, -6.0)


func strike() -> void:
	_rest = randf_range(9.0, 22.0)
	_thunder_in = randf_range(0.4, 1.6)
	var turn := randf() * TAU
	var foot := _target.global_position + Vector3(cos(turn), 0, sin(turn)) * AWAY
	Lightning.strike(get_parent(), foot + Vector3.UP * 70.0, foot, COLOR, 0.7, 0.3)
	var flicker := create_tween()
	for level: float in [2.2, 0.4, 1.6, 0.0]:
		flicker.tween_property(self, "light_energy", level, 0.07)
