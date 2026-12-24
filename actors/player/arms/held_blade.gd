class_name HeldBlade
extends RefCounted
## Призванное оружие в кулаке: как его достают, как оно светит и поворачивается в ударе.

## Расстояние от глаз до кулака в ударе и длина клинка.
const REACH := 0.52
const LENGTH := 1.0
const FIST := Vector3(0.0, -0.028, -0.095)
const REST := Vector3(-0.5, 0, 0.12)
const DRAW_SPEED := 5.0

## 0 рука пустая, 1 оружие в руке.
var drawn := 0.0

var _grip: HandRig
var _model: Node3D
var _weapon: WeaponData
var _light := OmniLight3D.new()
var _time := 0.0


func _init(grip: HandRig) -> void:
	_grip = grip
	_light.position = Vector3(0, 0.5, -0.4)
	_light.light_energy = 0.0
	_light.omni_range = 9.0
	_light.light_cull_mask &= ~HandRig.LAYER
	_grip.add_child(_light)


func hold(weapon: WeaponData) -> void:
	_weapon = weapon
	if weapon.is_claws():
		return
	if _model:
		_model.queue_free()
	_model = weapon.model.instantiate()
	_grip.add_child(_model)
	for mesh: MeshInstance3D in _model.find_children("*", "MeshInstance3D", true, false):
		HandRig.prepare(mesh)
	_light.light_color = weapon.light_color


func is_held() -> bool:
	return _weapon != null and not _weapon.is_claws()


func update(delta: float) -> void:
	_time += delta
	drawn = move_toward(drawn, 1.0 if is_held() else 0.0, delta * DRAW_SPEED)
	_light.light_energy = drawn * (2.2 + sin(_time * 20.0) * 0.3)


## swing: удар, который идёт сейчас, или null.
func pose(swing: ArmSwing, swing_time: float) -> void:
	if _model == null:
		return
	# Доставая оружие, вампир прокручивает его в кисти.
	var spin := (1.0 - drawn) * TAU
	_model.transform = Transform3D(Basis.from_euler(REST + Vector3(-spin, 0, 0)), FIST)
	if swing:
		var progress := swing_time / swing.data.duration
		var wanted := _grip.basis.inverse() * swing.blade(progress)
		_model.transform = _model.transform.interpolate_with(
			Transform3D(wanted, FIST), swing.weight(progress)
		)
