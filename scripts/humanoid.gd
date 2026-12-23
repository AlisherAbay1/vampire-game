class_name Humanoid
extends Node3D
## Временная модель персонажа из простых фигур с анимацией ходьбы и удара.
## Когда появятся настоящие модели, достаточно заменить этот узел.

var _left_arm: Node3D
var _right_arm: Node3D
var _left_leg: Node3D
var _right_leg: Node3D
var _cape: Node3D
var _materials: Array[StandardMaterial3D] = []
var _walk := 0.0
var _attack := 0.0
var _flash := 0.0
var _kneel := 0.0

var kneeling := false


func build(cloth: Color, skin: Color, glow: Color, bulk := 1.0, with_cape := false) -> void:
	var cloth_mat := _material(cloth)
	var skin_mat := _material(skin)
	var dark_mat := _material(cloth.darkened(0.45))
	var eye_mat := Fx.glow_material(glow, 4.0)

	_box(self, Vector3(0.55 * bulk, 0.7, 0.3 * bulk), Vector3(0, 1.15, 0), cloth_mat)
	_box(self, Vector3(0.57 * bulk, 0.1, 0.32 * bulk), Vector3(0, 0.84, 0), eye_mat if not with_cape else dark_mat)
	_box(self, Vector3(0.32, 0.34, 0.32), Vector3(0, 1.7, 0), skin_mat)
	_box(self, Vector3(0.36, 0.13, 0.36), Vector3(0, 1.89, 0.02), dark_mat)
	for side in [-1.0, 1.0]:
		_box(self, Vector3(0.07, 0.05, 0.03), Vector3(0.08 * side, 1.73, -0.165), eye_mat)

	var arm := Vector3(0.17 * bulk, 0.65, 0.17 * bulk)
	var shoulder := 0.275 * bulk + arm.x * 0.5 + 0.02
	_left_arm = _limb(Vector3(-shoulder, 1.45, 0), arm, cloth_mat, skin_mat)
	_right_arm = _limb(Vector3(shoulder, 1.45, 0), arm, cloth_mat, skin_mat)
	var leg := Vector3(0.21 * bulk, 0.8, 0.22 * bulk)
	_left_leg = _limb(Vector3(-0.14 * bulk, 0.8, 0), leg, dark_mat, dark_mat)
	_right_leg = _limb(Vector3(0.14 * bulk, 0.8, 0), leg, dark_mat, dark_mat)

	if with_cape:
		_cape = Node3D.new()
		_cape.position = Vector3(0, 1.5, 0.19)
		add_child(_cape)
		var cape_mat := _material(Color(0.45, 0.02, 0.06))
		_box(_cape, Vector3(0.75, 1.25, 0.04), Vector3(0, -0.6, 0), cape_mat)
		_box(self, Vector3(0.62, 0.28, 0.06), Vector3(0, 1.62, 0.2), cape_mat)


func attack() -> void:
	_attack = 1.0


func flash() -> void:
	_flash = 1.0


## speed: горизонтальная скорость в м/с.
func animate(speed: float, delta: float) -> void:
	_walk += speed * delta * 1.9
	var swing := sin(_walk) * clampf(speed / 6.0, 0.0, 1.0) * 0.8
	_left_leg.rotation.x = swing
	_right_leg.rotation.x = -swing
	_left_arm.rotation.x = -swing * 0.8
	_attack = move_toward(_attack, 0.0, delta * 4.0)
	_right_arm.rotation.x = swing * 0.8 + sin(_attack * PI) * 2.2
	_right_arm.rotation.z = -sin(_attack * PI) * 0.4
	if _cape:
		var lift := 0.1 + clampf(speed / 12.0, 0.0, 1.0) * 0.8 + sin(_walk * 0.7) * 0.05
		_cape.rotation.x = lerpf(_cape.rotation.x, -lift, minf(delta * 8.0, 1.0))
	_kneel = move_toward(_kneel, 1.0 if kneeling else 0.0, delta * 4.0)
	position.y = -0.4 * _kneel
	rotation.x = -0.35 * _kneel
	if _kneel > 0.0:
		_left_leg.rotation.x = lerpf(_left_leg.rotation.x, -1.3, _kneel)
		_right_leg.rotation.x = lerpf(_right_leg.rotation.x, 1.0, _kneel)
	if _flash > 0.0:
		_flash = move_toward(_flash, 0.0, delta * 6.0)
		for mat in _materials:
			mat.emission_energy_multiplier = _flash * 1.5


func _material(color: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.75
	mat.emission_enabled = true
	mat.emission = Color(1.0, 0.25, 0.2)
	mat.emission_energy_multiplier = 0.0
	_materials.append(mat)
	return mat


func _limb(pivot: Vector3, size: Vector3, mat: Material, end_mat: Material) -> Node3D:
	var node := Node3D.new()
	node.position = pivot
	add_child(node)
	_box(node, size, Vector3(0, -size.y * 0.5, 0), mat)
	_box(node, Vector3(size.x * 0.95, 0.14, size.z * 0.95), Vector3(0, -size.y - 0.05, 0), end_mat)
	return node


func _box(parent: Node3D, size: Vector3, pos: Vector3, mat: Material) -> void:
	var mesh := BoxMesh.new()
	mesh.size = size
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.material_override = mat
	node.position = pos
	parent.add_child(node)
