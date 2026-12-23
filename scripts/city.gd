class_name City
extends NavigationRegion3D
## Собирает ночной город из кварталов и строит по нему навигацию для NPC.
## Один и тот же city_seed всегда даёт один и тот же город.

@export var city_seed := 7
@export_range(3, 9, 2) var blocks := 5

const BLOCK := 24.0
const STREET := 12.0
const PITCH := BLOCK + STREET

const WALLS: Array[Color] = [
	Color(0.13, 0.11, 0.16), Color(0.17, 0.12, 0.12), Color(0.1, 0.12, 0.17), Color(0.15, 0.14, 0.13),
]

## Точки на улицах, где могут появляться враги.
var street_points: Array[Vector3] = []

## Карта навигации для крупных тварей: они не лезут в узкие щели.
var big_map: RID

var _big_region: RID
var _rng := RandomNumberGenerator.new()
var _materials := {}


func _ready() -> void:
	_rng.seed = city_seed
	var half := blocks / 2
	for x in range(-half, half + 1):
		for z in range(-half, half + 1):
			var center := Vector3(x * PITCH, 0, z * PITCH)
			_ground(center)
			if x == 0 and z == 0:
				_plaza(center)
			else:
				_block(center)
			_lamps(center)
	_border()
	_streets(half)
	_bake()


func half_size() -> float:
	return blocks * PITCH * 0.5


func _ground(center: Vector3) -> void:
	# Пол нарезан на плитки, чтобы на каждую приходилось немного фонарей.
	_box(center + Vector3(0, -0.5, 0), Vector3(PITCH, 1, PITCH), _flat("asphalt", Color(0.075, 0.075, 0.09), 0.55))
	_box(center + Vector3(0, 0.02, 0), Vector3(BLOCK, 0.04, BLOCK), _flat("sidewalk", Color(0.2, 0.19, 0.22), 0.9), false)


func _block(center: Vector3) -> void:
	var lot := BLOCK * 0.25
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			var pos := center + Vector3(sx * lot * 0.95, 0, sz * lot * 0.95)
			if _rng.randf() < 0.1:
				_box(pos + Vector3.UP * 0.6, Vector3(3.0, 1.2, 1.4), _flat("dumpster", Color(0.08, 0.2, 0.14), 0.7))
				continue
			_building(pos, Vector3(_rng.randf_range(8.0, 9.4), _rng.randf_range(9.0, 30.0), _rng.randf_range(8.0, 9.4)))


func _building(pos: Vector3, size: Vector3) -> void:
	var index := _rng.randi() % WALLS.size()
	_box(pos + Vector3.UP * size.y * 0.5, size, _facade(index))
	var roof := _flat("roof", Color(0.06, 0.055, 0.075), 0.9)
	_box(pos + Vector3.UP * (size.y + 0.2), Vector3(size.x + 0.5, 0.4, size.z + 0.5), roof, false)
	if _rng.randf() < 0.5:
		var tank := Vector3(_rng.randf_range(1.5, 3.0), _rng.randf_range(1.5, 3.0), 2.0)
		_box(pos + Vector3(1.0, size.y + tank.y * 0.5, -1.0), tank, roof, false)


## Центральная площадь: здесь начинается игра.
func _plaza(center: Vector3) -> void:
	var stone := _flat("stone", Color(0.3, 0.28, 0.33), 0.8)
	_box(center + Vector3(0, 0.4, -5), Vector3(4, 0.8, 4), stone)
	_box(center + Vector3(0, 3.8, -5), Vector3(1.2, 6, 1.2), stone)
	var gem := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = 0.7
	mesh.height = 1.4
	gem.mesh = mesh
	gem.material_override = Fx.glow_material(Color(1.0, 0.05, 0.12), 4.0)
	gem.position = center + Vector3(0, 7.5, -5)
	add_child(gem)
	_light(center + Vector3(0, 7.5, -5), Color(1.0, 0.1, 0.15), 3.0, 16.0)
	for side in [-1.0, 1.0]:
		_box(center + Vector3(8 * side, 0.3, 2), Vector3(0.8, 0.6, 4), stone)


func _lamps(center: Vector3) -> void:
	var offset := BLOCK * 0.5 - 0.5
	for side in [-1.0, 1.0]:
		var pos := center + Vector3(offset * side, 0, -offset * side)
		_box(pos + Vector3.UP * 2.4, Vector3(0.16, 4.8, 0.16), _flat("pole", Color(0.05, 0.05, 0.06), 0.5))
		_box(pos + Vector3.UP * 4.9, Vector3(0.6, 0.25, 0.6), _lamp_material(), false)
		_light(pos + Vector3.UP * 4.5, Color(1.0, 0.68, 0.36), 3.2, 15.0)


func _streets(half: int) -> void:
	var dashes: Array[Transform3D] = []
	for i in range(-half, half + 2):
		var line := (i - 0.5) * PITCH
		var on_edge := i == -half or i == half + 1
		for j in range(-half, half + 1):
			for side in [-9.0, 0.0, 9.0]:
				if on_edge:
					continue
				var along: float = j * PITCH + side
				street_points.append(Vector3(line, 0.1, along))
				street_points.append(Vector3(along, 0.1, line))
			for d in 6:
				if on_edge:
					break
				var at := j * PITCH - 12.5 + d * 5.0
				dashes.append(Transform3D(Basis.IDENTITY, Vector3(line, 0.02, at)))
				dashes.append(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(at, 0.02, line)))
			if not on_edge and _rng.randf() < 0.55:
				_car(Vector3(line + 4.6, 0, j * PITCH + _rng.randf_range(-7, 7)))
	var mark := BoxMesh.new()
	mark.size = Vector3(0.18, 0.02, 2.2)
	mark.material = _flat("mark", Color(0.6, 0.58, 0.5), 0.8)
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.mesh = mark
	multi.instance_count = dashes.size()
	for k in dashes.size():
		multi.set_instance_transform(k, dashes[k])
	var node := MultiMeshInstance3D.new()
	node.multimesh = multi
	add_child(node)


func _car(pos: Vector3) -> void:
	var colors := [Color(0.35, 0.05, 0.06), Color(0.08, 0.12, 0.25), Color(0.3, 0.3, 0.32), Color(0.04, 0.04, 0.05)]
	var index := _rng.randi() % colors.size()
	var paint := _flat("car%d" % index, colors[index], 0.25)
	_box(pos + Vector3.UP * 0.65, Vector3(1.8, 0.7, 4.2), paint)
	_box(pos + Vector3(0, 1.25, 0.2), Vector3(1.6, 0.55, 2.2), _flat("glass", Color(0.02, 0.03, 0.05), 0.1))
	for x in [-0.9, 0.9]:
		for z in [-1.3, 1.3]:
			_box(pos + Vector3(x, 0.33, z), Vector3(0.25, 0.66, 0.66), _flat("tire", Color(0.02, 0.02, 0.02), 0.9), false)


## Стена домов по краю, за неё нельзя выйти.
func _border() -> void:
	var edge := half_size()
	var length := edge * 2.0
	for i in int(length / 12.0):
		var along := -edge + 6.0 + i * 12.0
		for side in [-1.0, 1.0]:
			for flip in [false, true]:
				var h := _rng.randf_range(14.0, 34.0)
				var pos := Vector3(along, h * 0.5, side * (edge + 5.0))
				var size := Vector3(12, h, 10)
				if flip:
					pos = Vector3(pos.z, pos.y, pos.x)
					size = Vector3(size.z, size.y, size.x)
				_box(pos, size, _facade(_rng.randi() % WALLS.size()))


func _bake() -> void:
	navigation_mesh = _nav_settings(0.75)
	bake_navigation_mesh(false)
	var big := _nav_settings(1.25)
	var source := NavigationMeshSourceGeometryData3D.new()
	NavigationServer3D.parse_source_geometry_data(big, source, self)
	NavigationServer3D.bake_from_source_geometry_data(big, source)
	big_map = NavigationServer3D.map_create()
	NavigationServer3D.map_set_active(big_map, true)
	_big_region = NavigationServer3D.region_create()
	NavigationServer3D.region_set_map(_big_region, big_map)
	NavigationServer3D.region_set_navigation_mesh(_big_region, big)


func _exit_tree() -> void:
	NavigationServer3D.free_rid(_big_region)
	NavigationServer3D.free_rid(big_map)


func _nav_settings(radius: float) -> NavigationMesh:
	var mesh := NavigationMesh.new()
	mesh.geometry_parsed_geometry_type = NavigationMesh.PARSED_GEOMETRY_STATIC_COLLIDERS
	mesh.geometry_collision_mask = 1
	mesh.cell_size = 0.25
	mesh.cell_height = 0.25
	mesh.agent_radius = radius
	mesh.agent_height = 2.0
	mesh.agent_max_climb = 0.25
	# Навигация нужна только на земле, крыши отрезаем.
	var edge := half_size()
	mesh.filter_baking_aabb = AABB(Vector3(-edge, -1, -edge), Vector3(edge * 2, 4, edge * 2))
	return mesh


# --- Кирпичики ---

func _box(pos: Vector3, size: Vector3, mat: Material, solid := true) -> void:
	var mesh := BoxMesh.new()
	mesh.size = size
	var visual := MeshInstance3D.new()
	visual.mesh = mesh
	visual.material_override = mat
	visual.position = pos
	add_child(visual)
	if not solid:
		return
	var shape := BoxShape3D.new()
	shape.size = size
	var collision := CollisionShape3D.new()
	collision.shape = shape
	var body := StaticBody3D.new()
	body.add_child(collision)
	body.position = pos
	add_child(body)


func _light(pos: Vector3, color: Color, energy: float, reach: float) -> void:
	var light := OmniLight3D.new()
	light.position = pos
	light.light_color = color
	light.light_energy = energy
	light.omni_range = reach
	light.distance_fade_enabled = true
	light.distance_fade_begin = 70.0
	add_child(light)


func _flat(key: String, color: Color, roughness: float) -> StandardMaterial3D:
	if not _materials.has(key):
		var mat := StandardMaterial3D.new()
		mat.albedo_color = color
		mat.roughness = roughness
		_materials[key] = mat
	return _materials[key]


func _lamp_material() -> StandardMaterial3D:
	if not _materials.has("lamp"):
		_materials["lamp"] = Fx.glow_material(Color(1.0, 0.75, 0.45), 4.0)
	return _materials["lamp"]


func _facade(index: int) -> ShaderMaterial:
	var key := "facade%d" % index
	if not _materials.has(key):
		var mat := ShaderMaterial.new()
		mat.shader = preload("res://shaders/building.gdshader")
		mat.set_shader_parameter("wall_color", WALLS[index])
		_materials[key] = mat
	return _materials[key]
