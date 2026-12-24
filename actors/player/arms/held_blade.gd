class_name HeldBlade
extends RefCounted
## Призванное оружие в кулаке: как его достают, как оно светит и поворачивается в ударе.

## Расстояние от глаз до кулака в ударе и длина клинка.
const REACH := 0.52
const LENGTH := 1.0
const FIST := Vector3(0.0, -0.028, -0.095)
const REST := Vector3(-0.5, 0, 0.12)
## Клинок в руке повёрнут лезвием вперёд, к врагу. Чуть меньше прямого угла: видна и грань.
const EDGE_TURN := 1.3
const HOT_BLADE := preload("res://fx/shaders/blade.gdshader")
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


## null значит, что рука пустая.
func hold(weapon: WeaponData) -> void:
	_weapon = weapon
	if not is_held():
		return
	if _model:
		_model.queue_free()
	_model = weapon.model.instantiate()
	_grip.add_child(_model)
	for mesh: MeshInstance3D in _model.find_children("*", "MeshInstance3D", true, false):
		HandRig.prepare(mesh)
		_heat(mesh, weapon)
		if not weapon.essences.is_empty():
			_infuse(mesh, weapon)
	_smoke(weapon)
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
	var turn := Basis.from_euler(REST + Vector3(-spin, 0, 0)) * Basis(Vector3.UP, EDGE_TURN)
	_model.transform = Transform3D(turn, FIST)
	if swing:
		var progress := swing_time / swing.data.duration
		var wanted := _grip.basis.inverse() * swing.blade(progress)
		_model.transform = _model.transform.interpolate_with(
			Transform3D(wanted, FIST), swing.weight(progress)
		)


## У самых глаз ровное свечение слепит, поэтому клинок в руке раскалён только по кромке.
## Пропитанный светится цветом чужой природы.
func _heat(mesh: MeshInstance3D, weapon: WeaponData) -> void:
	for i in mesh.mesh.get_surface_count():
		var source := mesh.mesh.surface_get_material(i) as BaseMaterial3D
		if source == null or source.resource_name != CreatureSkin.GLOW:
			continue
		var hot := ShaderMaterial.new()
		hot.shader = HOT_BLADE
		var own := source.emission
		var tint := own if weapon.essences.is_empty() else weapon.essences[0].color
		hot.set_shader_parameter(&"tint", tint)
		mesh.set_surface_override_material(i, hot)


## Чужая природа проступает на клинке.
func _infuse(mesh: MeshInstance3D, weapon: WeaponData) -> void:
	var coat := MatterCoat.material(weapon.essences[0], weapon.essences[-1])
	coat.set_shader_parameter(&"detail", MatterCoat.NEAR_DETAIL)
	mesh.material_overlay = coat


## Пламя, пар или тьма, которые стекают с клинка: чужие, если они есть, иначе свои.
func _smoke(weapon: WeaponData) -> void:
	var blade := AABB(Vector3(-0.03, 0.15, -0.03), Vector3(0.06, LENGTH * 0.8, 0.06))
	var haze: CPUParticles3D
	if not weapon.essences.is_empty():
		haze = MatterCoat.haze(weapon.essences[0], blade)
	elif weapon.matter != Matter.Kind.AUTO:
		var color := weapon.light_color
		haze = MatterCoat.cloud(weapon.matter, color, color.lightened(0.4), blade)
	if haze:
		haze.layers = HandRig.LAYER
		_model.add_child(haze)
