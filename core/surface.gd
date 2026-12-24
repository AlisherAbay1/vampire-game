class_name Surface
## Поиск поверхности под точкой: улица это, крыша или мост.


static func below(world: World3D, point: Vector3, depth := 60.0) -> Vector3:
	var from := point + Vector3.UP * 0.6
	var query := PhysicsRayQueryParameters3D.create(from, from + Vector3.DOWN * depth, Layers.WORLD)
	var hit := world.direct_space_state.intersect_ray(query)
	return point if hit.is_empty() else hit.position
