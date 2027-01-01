class_name CityNavigation
extends Node
## Три карты дорог: обычная для людей, вторая для крупных тварей, которые не пролезают
## в узкие щели, и третья для великанов: им мешает и то, что нависает над улицей.

const HUMAN_RADIUS := 0.75
const BIG_RADIUS := 1.25
const HUMAN_HEIGHT := 2.0
## Под навесом или балконом ниже этого не пройти, и дорога его обходит.
const BIG_HEIGHT := 4.0
const GIANT_HEIGHT := 6.5
## Дороги нужны только на земле: всё, что выше, это уже крыши.
const ROOFS := 3.0

var big_map: RID
var giant_map: RID

var _regions: Array[RID] = []


func _exit_tree() -> void:
	for rid: RID in _regions + [big_map, giant_map]:
		NavigationServer3D.free_rid(rid)


## По какой карте ходить такому существу.
func map_for(data: EnemyData) -> RID:
	if not data.is_big():
		return (get_parent() as NavigationRegion3D).get_navigation_map()
	return giant_map if data.height > BIG_HEIGHT else big_map


## Все карты считаются разом, каждая в своём потоке: так загрузка втрое короче.
func bake(region: NavigationRegion3D, half_size: float) -> void:
	var meshes: Array[NavigationMesh] = [
		_settings(HUMAN_RADIUS, HUMAN_HEIGHT, half_size),
		_settings(BIG_RADIUS, BIG_HEIGHT, half_size),
		_settings(BIG_RADIUS, GIANT_HEIGHT, half_size)
	]
	var source := NavigationMeshSourceGeometryData3D.new()
	NavigationServer3D.parse_source_geometry_data(meshes[0], source, region)
	var task := WorkerThreadPool.add_group_task(
		func(i: int) -> void:
			NavigationServer3D.bake_from_source_geometry_data(meshes[i], source)
			_cut_roofs(meshes[i]),
		meshes.size(),
		-1,
		true
	)
	WorkerThreadPool.wait_for_group_task_completion(task)
	region.navigation_mesh = meshes[0]
	big_map = _open(meshes[1])
	giant_map = _open(meshes[2])


func _open(mesh: NavigationMesh) -> RID:
	var map := NavigationServer3D.map_create()
	NavigationServer3D.map_set_merge_rasterizer_cell_scale(
		map, ProjectSettings.get_setting("navigation/3d/merge_rasterizer_cell_scale")
	)
	NavigationServer3D.map_set_active(map, true)
	var region := NavigationServer3D.region_create()
	NavigationServer3D.region_set_map(region, map)
	NavigationServer3D.region_set_navigation_mesh(region, mesh)
	_regions.append(region)
	return map


func _settings(radius: float, height: float, half: float) -> NavigationMesh:
	var mesh := NavigationMesh.new()
	mesh.geometry_parsed_geometry_type = NavigationMesh.PARSED_GEOMETRY_STATIC_COLLIDERS
	mesh.geometry_collision_mask = Layers.WORLD
	mesh.cell_size = 0.25
	mesh.cell_height = 0.25
	mesh.agent_radius = radius
	mesh.agent_height = height
	mesh.agent_max_climb = 0.25
	# Всё, что нависает над дорогой, должно попасть в расчёт, иначе о него ударятся головой.
	var top := ROOFS + height
	mesh.filter_baking_aabb = AABB(Vector3(-half, -1, -half), Vector3(half * 2, top, half * 2))
	return mesh


## Крыши тоже плоские, но дорог по ним нет.
func _cut_roofs(mesh: NavigationMesh) -> void:
	var corners := mesh.get_vertices()
	var ground: Array[PackedInt32Array] = []
	for i in mesh.get_polygon_count():
		var polygon := mesh.get_polygon(i)
		if Array(polygon).all(func(corner: int) -> bool: return corners[corner].y < ROOFS):
			ground.append(polygon)
	mesh.clear_polygons()
	for polygon in ground:
		mesh.add_polygon(polygon)
