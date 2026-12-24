class_name CityKit
extends RefCounted
## Набор «кирпичиков» для строителей кварталов.
## Одинаковые детали одного квартала собираются в MultiMesh, чтобы не плодить узлы.

const FACADE_SHADER := preload("res://world/building.gdshader")
const FACADES: Array[Color] = [
	Color(0.13, 0.11, 0.16),
	Color(0.17, 0.12, 0.12),
	Color(0.1, 0.12, 0.17),
	Color(0.15, 0.14, 0.13)
]

var rng: RandomNumberGenerator

var _parent: Node3D
var _materials: Dictionary[String, Material] = {}
var _meshes: Dictionary[String, Mesh] = {}
## "сетка|материал" -> Array[Transform3D]
var _batches := {}
var _body: StaticBody3D


func _init(parent: Node3D, random: RandomNumberGenerator) -> void:
	_parent = parent
	rng = random


## Начинает новый кусок города. Всё до finish() попадёт в него.
func begin() -> void:
	_batches.clear()
	_body = StaticBody3D.new()


func finish() -> void:
	_parent.add_child(_body)
	for key: String in _batches:
		var names := key.split("|")
		var transforms: Array = _batches[key]
		var multi := MultiMesh.new()
		multi.transform_format = MultiMesh.TRANSFORM_3D
		multi.mesh = _meshes[names[0]]
		multi.instance_count = transforms.size()
		for i in transforms.size():
			multi.set_instance_transform(i, transforms[i])
		var node := MultiMeshInstance3D.new()
		node.multimesh = multi
		node.material_override = _materials[names[1]]
		_parent.add_child(node)


# --- Формы ---


func box(
	at: Vector3, size: Vector3, material: String, solid := true, angles := Vector3.ZERO
) -> void:
	_put("box", at, size, material, angles)
	if solid:
		var shape := BoxShape3D.new()
		shape.size = size
		_collide(shape, at, angles)


func cylinder(at: Vector3, radius: float, height: float, material: String, solid := true) -> void:
	_put("cylinder", at, Vector3(radius * 2, height, radius * 2), material, Vector3.ZERO)
	if solid:
		var shape := CylinderShape3D.new()
		shape.radius = radius
		shape.height = height
		_collide(shape, at, Vector3.ZERO)


func cone(
	at: Vector3, radius: float, height: float, material: String, angles := Vector3.ZERO
) -> void:
	_put("cone", at, Vector3(radius * 2, height, radius * 2), material, angles)


func sphere(at: Vector3, size: Vector3, material: String) -> void:
	_put("sphere", at, size, material, Vector3.ZERO)


## Двускатная крыша. size: ширина, высота конька, длина.
func gable(at: Vector3, size: Vector3, material: String, angles := Vector3.ZERO) -> void:
	_put("prism", at, size, material, angles)


func light(at: Vector3, color: Color, energy: float, reach: float) -> void:
	var node := OmniLight3D.new()
	node.position = at
	node.light_color = color
	node.light_energy = energy
	node.omni_range = reach
	node.distance_fade_enabled = true
	node.distance_fade_begin = 60.0
	_parent.add_child(node)


# --- Материалы ---


func flat(name: String, color: Color, roughness := 0.8, metallic := 0.0) -> String:
	if not _materials.has(name):
		var material := StandardMaterial3D.new()
		material.albedo_color = color
		material.roughness = roughness
		material.metallic = metallic
		_materials[name] = material
	return name


func glow(name: String, color: Color, energy := 4.0) -> String:
	if not _materials.has(name):
		var material := Fx.glow_material(color, energy)
		material.transparency = BaseMaterial3D.TRANSPARENCY_DISABLED
		_materials[name] = material
	return name


func facade(index: int) -> String:
	var name := "facade%d" % index
	if not _materials.has(name):
		var material := ShaderMaterial.new()
		material.shader = FACADE_SHADER
		material.set_shader_parameter(&"wall_color", FACADES[index])
		_materials[name] = material
	return name


func random_facade() -> String:
	return facade(rng.randi() % FACADES.size())


func _put(mesh: String, at: Vector3, size: Vector3, material: String, angles: Vector3) -> void:
	if not _meshes.has(mesh):
		_meshes[mesh] = _unit_mesh(mesh)
	var key := mesh + "|" + material
	if not _batches.has(key):
		_batches[key] = []
	var turned := Basis.from_euler(angles) * Basis.from_scale(size)
	_batches[key].append(Transform3D(turned, at))


func _collide(shape: Shape3D, at: Vector3, angles: Vector3) -> void:
	var collision := CollisionShape3D.new()
	collision.shape = shape
	collision.position = at
	collision.rotation = angles
	_body.add_child(collision)


## Сетки единичного размера, нужный размер задаёт масштаб.
func _unit_mesh(name: String) -> Mesh:
	match name:
		"cylinder", "cone":
			var round_mesh := CylinderMesh.new()
			round_mesh.top_radius = 0.5 if name == "cylinder" else 0.0
			round_mesh.bottom_radius = 0.5
			round_mesh.height = 1.0
			round_mesh.radial_segments = 12
			round_mesh.rings = 1
			return round_mesh
		"sphere":
			var ball := SphereMesh.new()
			ball.radial_segments = 20
			ball.rings = 10
			return ball
		"prism":
			var prism := PrismMesh.new()
			prism.size = Vector3.ONE
			return prism
	return BoxMesh.new()
