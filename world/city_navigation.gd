class_name CityNavigation
extends Node
## Две карты навигации: обычная для людей и отдельная для крупных тварей,
## которые не пролезают в узкие щели.

const HUMAN_RADIUS := 0.75
const BIG_RADIUS := 1.25

var big_map: RID

var _big_region: RID


func _exit_tree() -> void:
	NavigationServer3D.free_rid(_big_region)
	NavigationServer3D.free_rid(big_map)


## Обе карты считаются разом, каждая в своём потоке: так загрузка вдвое короче.
func bake(region: NavigationRegion3D, half_size: float) -> void:
	var meshes: Array[NavigationMesh] = [
		_settings(HUMAN_RADIUS, half_size), _settings(BIG_RADIUS, half_size)
	]
	var source := NavigationMeshSourceGeometryData3D.new()
	NavigationServer3D.parse_source_geometry_data(meshes[0], source, region)
	var task := WorkerThreadPool.add_group_task(
		func(i: int) -> void: NavigationServer3D.bake_from_source_geometry_data(meshes[i], source),
		meshes.size(),
		-1,
		true
	)
	WorkerThreadPool.wait_for_group_task_completion(task)
	region.navigation_mesh = meshes[0]
	big_map = NavigationServer3D.map_create()
	NavigationServer3D.map_set_merge_rasterizer_cell_scale(
		big_map, ProjectSettings.get_setting("navigation/3d/merge_rasterizer_cell_scale")
	)
	NavigationServer3D.map_set_active(big_map, true)
	_big_region = NavigationServer3D.region_create()
	NavigationServer3D.region_set_map(_big_region, big_map)
	NavigationServer3D.region_set_navigation_mesh(_big_region, meshes[1])


func _settings(radius: float, half: float) -> NavigationMesh:
	var mesh := NavigationMesh.new()
	mesh.geometry_parsed_geometry_type = NavigationMesh.PARSED_GEOMETRY_STATIC_COLLIDERS
	mesh.geometry_collision_mask = Layers.WORLD
	mesh.cell_size = 0.25
	mesh.cell_height = 0.25
	mesh.agent_radius = radius
	mesh.agent_height = 2.0
	mesh.agent_max_climb = 0.25
	# Навигация нужна только на земле, крыши отрезаем.
	mesh.filter_baking_aabb = AABB(Vector3(-half, -1, -half), Vector3(half * 2, 4, half * 2))
	return mesh
