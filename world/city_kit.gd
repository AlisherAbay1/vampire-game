class_name CityKit
extends RefCounted
## Набор «кирпичиков» для строителей кварталов.
## Одинаковые детали одного квартала собираются в MultiMesh, чтобы не плодить узлы.

enum Facade { FLATS, GLASS, GOTHIC, BRICK }
enum Ground { ASPHALT, TILES, COBBLES, GRASS, SNOW, ICE, BASALT, LAVA }

const FACADE_SHADER := preload("res://world/facade.gdshader")
const FOLIAGE_SHADER := preload("res://world/foliage.gdshader")
const GROUND_SHADER := preload("res://world/ground.gdshader")
## Стены по стилям: в каждом несколько цветов, чтобы дома не повторялись.
const WALLS: Dictionary[Facade, Array] = {
	Facade.FLATS:
	[
		Color(0.24, 0.17, 0.2),
		Color(0.3, 0.17, 0.14),
		Color(0.17, 0.2, 0.28),
		Color(0.27, 0.24, 0.2),
		Color(0.16, 0.22, 0.21)
	],
	Facade.GLASS: [Color(0.07, 0.08, 0.13), Color(0.1, 0.07, 0.14), Color(0.06, 0.1, 0.12)],
	Facade.GOTHIC: [Color(0.3, 0.27, 0.3), Color(0.24, 0.2, 0.25), Color(0.36, 0.29, 0.24)],
	Facade.BRICK: [Color(0.3, 0.13, 0.1), Color(0.24, 0.16, 0.13)],
}
const WINDOW_LIGHT: Dictionary[Facade, Color] = {
	Facade.FLATS: Color(1.0, 0.72, 0.38),
	Facade.GLASS: Color(0.55, 0.75, 1.0),
	Facade.GOTHIC: Color(1.0, 0.5, 0.2),
	Facade.BRICK: Color(1.0, 0.6, 0.15),
}
const LIT_SHARE: Dictionary[Facade, float] = {
	Facade.FLATS: 0.3, Facade.GLASS: 0.24, Facade.GOTHIC: 0.4, Facade.BRICK: 0.35
}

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


## Готовый узел со своим поведением, например лава.
func attach(node: Node3D) -> void:
	_parent.add_child(node)


## Невидимая преграда для составных предметов.
func wall(at: Vector3, size: Vector3, angles := Vector3.ZERO) -> void:
	var shape := BoxShape3D.new()
	shape.size = size
	_collide(shape, at, angles)


## Круглая балка между двумя точками.
func beam(from: Vector3, to: Vector3, radius: float, material: String) -> void:
	var dir := to - from
	var angles := Quaternion(Vector3.UP, dir.normalized()).get_euler()
	var size := Vector3(radius * 2, dir.length(), radius * 2)
	_put("cylinder", (from + to) * 0.5, size, material, angles)


## Диск на ребре: колесо или закруглённый верх плиты. turn поворачивает вокруг вертикали.
func disc(at: Vector3, radius: float, width: float, material: String, turn := 0.0) -> void:
	var angles := Vector3(0, turn, PI * 0.5)
	_put("cylinder", at, Vector3(radius * 2, width, radius * 2), material, angles)


func pyramid(at: Vector3, radius: float, height: float, material: String) -> void:
	_put("pyramid", at, Vector3(radius * 2, height, radius * 2), material, Vector3(0, PI * 0.25, 0))
	# Крышечки фонарей и столбов не мешают, а по кровле можно ходить.
	if radius > 1.0:
		var foot := radius * sqrt(0.5)
		_collide_roof(at, Vector3(foot * 2, height, foot * 2), 0.0, Vector3.ZERO)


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
	_collide_roof(at, size, size.z, angles)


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


func facade(style: Facade, index: int) -> String:
	var name := "facade%d_%d" % [style, index]
	if not _materials.has(name):
		var material := ShaderMaterial.new()
		material.shader = FACADE_SHADER
		material.set_shader_parameter(&"style", style)
		material.set_shader_parameter(&"wall_color", WALLS[style][index])
		material.set_shader_parameter(&"light_color", WINDOW_LIGHT[style])
		material.set_shader_parameter(&"lit_share", LIT_SHARE[style])
		_materials[name] = material
	return name


func random_facade(style: Facade) -> String:
	return facade(style, rng.randi() % WALLS[style].size())


func foliage(name: String, color: Color) -> String:
	if not _materials.has(name):
		var material := ShaderMaterial.new()
		material.shader = FOLIAGE_SHADER
		material.set_shader_parameter(&"color", color)
		_materials[name] = material
	return name


func ground(name: String, style: Ground, color: Color) -> String:
	if not _materials.has(name):
		var material := ShaderMaterial.new()
		material.shader = GROUND_SHADER
		material.set_shader_parameter(&"style", style)
		material.set_shader_parameter(&"color", color)
		_materials[name] = material
	return name


func _put(mesh: String, at: Vector3, size: Vector3, material: String, angles: Vector3) -> void:
	if not _meshes.has(mesh):
		_meshes[mesh] = _unit_mesh(mesh)
	var key := mesh + "|" + material
	if not _batches.has(key):
		_batches[key] = []
	var turned := Basis.from_euler(angles) * Basis.from_scale(size)
	_batches[key].append(Transform3D(turned, at))


## Скат крыши, по которому можно ходить. ridge: длина конька, 0 даёт пирамиду.
func _collide_roof(at: Vector3, size: Vector3, ridge: float, angles: Vector3) -> void:
	var half := size * 0.5
	var points := PackedVector3Array()
	for side: float in [-1.0, 1.0]:
		points.append(Vector3(half.x, -half.y, half.z * side))
		points.append(Vector3(-half.x, -half.y, half.z * side))
		points.append(Vector3(0, half.y, ridge * 0.5 * side))
	var shape := ConvexPolygonShape3D.new()
	shape.points = points
	_collide(shape, at, angles)


func _collide(shape: Shape3D, at: Vector3, angles: Vector3) -> void:
	var collision := CollisionShape3D.new()
	collision.shape = shape
	collision.position = at
	collision.rotation = angles
	_body.add_child(collision)


## Сетки единичного размера, нужный размер задаёт масштаб.
func _unit_mesh(name: String) -> Mesh:
	match name:
		"cylinder", "cone", "pyramid":
			var round_mesh := CylinderMesh.new()
			round_mesh.top_radius = 0.5 if name == "cylinder" else 0.0
			round_mesh.bottom_radius = 0.5
			round_mesh.height = 1.0
			round_mesh.radial_segments = 4 if name == "pyramid" else 12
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
