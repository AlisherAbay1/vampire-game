class_name HeldBlade
extends RefCounted
## Призванное оружие в кулаке: как его достают, как оно светит и поворачивается в ударе.

## Расстояние от глаз до кулака в ударе.
const REACH := 0.52
const FIST := Vector3(0.0, -0.028, -0.095)
const REST := Vector3(-0.5, 0, 0.12)
## Клинок в руке повёрнут лезвием вперёд, к врагу. Чуть меньше прямого угла: видна и грань.
const EDGE_TURN := 1.3
const DRAW_SPEED := 5.0
## Длинное оружие без дела держат ближе к острию, иначе оно уходит за край взгляда.
const CHOKE := 0.85
## Брошенное оружие появляется в руке чуть позже обычного.
const TOSSED := -2.0

## 0 рука пустая, 1 оружие в руке.
var drawn := 0.0

var _grip: HandRig
var _model: Node3D
var _joints: WeaponJoints
var _weapon: WeaponData
var _light := OmniLight3D.new()
var _time := 0.0
var _delta := 0.0
var _slip := 0.0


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
	_joints = WeaponJoints.new(_model)
	for mesh: MeshInstance3D in _model.find_children("*", "MeshInstance3D", true, false):
		HandRig.prepare(mesh)
		_heat(mesh)
		if not weapon.essences.is_empty():
			_infuse(mesh, weapon)
	_slip = maxf(weapon.length - 1.0, 0.0) * CHOKE
	_smoke()
	_light.light_color = weapon.light_color


func is_held() -> bool:
	return _weapon != null and not _weapon.is_claws()


## Оружие улетело из руки и скоро соберётся в ней заново.
func toss() -> void:
	if is_held():
		drawn = TOSSED


func update(delta: float) -> void:
	_time += delta
	_delta = delta
	drawn = move_toward(drawn, 1.0 if is_held() else 0.0, delta * DRAW_SPEED)
	_light.light_energy = maxf(drawn, 0.0) * (2.2 + sin(_time * 20.0) * 0.3)


## swing: удар, который идёт сейчас, или null.
func pose(swing: ArmSwing, swing_time: float) -> void:
	if _model == null:
		return
	# Доставая оружие, вампир прокручивает его в кисти.
	var spin := (1.0 - drawn) * TAU
	var turn := Basis.from_euler(REST + Vector3(-spin, 0, 0)) * Basis(Vector3.UP, EDGE_TURN)
	_model.transform = Transform3D(turn, FIST - turn.y * _slip)
	var progress := 0.0
	var strike := 0.0
	if swing:
		progress = swing_time / swing.data.duration
		strike = swing.weight(progress)
		var stretch := Basis.from_scale(Vector3(1.0, swing.data.stretch, 1.0))
		var wanted := _grip.basis.inverse() * swing.blade(progress) * stretch
		_model.transform = _model.transform.interpolate_with(Transform3D(wanted, FIST), strike)
	_joints.update(_delta, strike, progress)


## Выкованное горит цветами обеих половин, пропитанное цветом чужой природы, прочее своим.
func _heat(mesh: MeshInstance3D) -> void:
	if not _weapon.halves.is_empty():
		WeaponLook.heat(mesh, _weapon.halves[0].color, _weapon.halves[1].color)
		return
	var tint := WeaponLook.own_color(mesh)
	if not _weapon.essences.is_empty():
		tint = _weapon.essences[0].color
	WeaponLook.heat(mesh, tint, tint, false)


## Чужая природа проступает на клинке.
func _infuse(mesh: MeshInstance3D, weapon: WeaponData) -> void:
	var coat := MatterCoat.material(weapon.essences[0], weapon.essences[-1])
	coat.set_shader_parameter(&"detail", MatterCoat.NEAR_DETAIL)
	mesh.material_overlay = coat


## Пламя, пар или тьма, которые стекают с клинка: с выкованного обе природы, с пропитанного
## чужая, с обычного своя.
func _smoke() -> void:
	var blade := AABB(Vector3(-0.03, 0.15, -0.03), Vector3(0.06, _weapon.length * 0.8, 0.06))
	if not _weapon.halves.is_empty():
		_smoke_halves(blade)
	elif not _weapon.essences.is_empty():
		_add_haze(MatterCoat.haze(_weapon.essences[0], blade), _model)
	elif _weapon.matter != Matter.Kind.AUTO:
		var color := _weapon.light_color
		_add_haze(MatterCoat.cloud(_weapon.matter, color, color.lightened(0.4), blade), _model)


func _smoke_halves(blade: AABB) -> void:
	var where: Node3D = _model
	if _joints.head >= 0:
		# С цепного оружия дымится груз, а не рукоять.
		var hook := BoneAttachment3D.new()
		_joints.skeleton().add_child(hook)
		hook.bone_idx = _joints.head
		where = hook
		blade = AABB(Vector3.ONE * -0.12, Vector3(0.24, 0.36, 0.24))
	var other := blade
	if _weapon.double_ended:
		other.position.y = -blade.end.y
	_add_haze(MatterCoat.haze(_weapon.halves[0], blade), where)
	_add_haze(MatterCoat.haze(_weapon.halves[1], other), where)


func _add_haze(haze: CPUParticles3D, to: Node3D) -> void:
	haze.layers = HandRig.LAYER
	to.add_child(haze)
