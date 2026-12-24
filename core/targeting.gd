class_name Targeting
## Поиск врагов вокруг точки. Общий для когтей, способностей и снарядов.


static func all(tree: SceneTree) -> Array[Enemy]:
	var list: Array[Enemy] = []
	for node in tree.get_nodes_in_group(&"enemies"):
		list.append(node as Enemy)
	return list


## Враги, чей край не дальше reach от точки.
static func in_radius(tree: SceneTree, point: Vector3, reach: float) -> Array[Enemy]:
	return all(tree).filter(func(enemy: Enemy) -> bool: return enemy.gap_to(point) <= reach)


## Враги в секторе перед точкой. half_angle в радианах.
static func in_cone(
	tree: SceneTree, point: Vector3, forward: Vector3, reach: float, half_angle: float, near := 1.0
) -> Array[Enemy]:
	return in_radius(tree, point, reach).filter(
		func(enemy: Enemy) -> bool:
			var to := enemy.global_position - point
			to.y = 0.0
			# Врага вплотную задеваем всегда.
			return enemy.gap_to(point) <= near or to.normalized().dot(forward) >= cos(half_angle)
	)


static func nearest(
	tree: SceneTree, point: Vector3, reach: float, skip: Array[Enemy] = []
) -> Enemy:
	var best: Enemy = null
	var best_distance := reach
	for enemy in all(tree):
		var distance := enemy.center().distance_to(point)
		if distance < best_distance and enemy not in skip:
			best = enemy
			best_distance = distance
	return best


## Враг, ближайший к лучу взгляда и не закрытый стеной.
static func along_ray(
	world: World3D, tree: SceneTree, from: Vector3, dir: Vector3, reach: float
) -> Enemy:
	var best: Enemy = null
	var best_match := 0.86
	for enemy in all(tree):
		var to := enemy.center() - from
		var similarity := to.normalized().dot(dir)
		if (
			to.length() < reach
			and similarity > best_match
			and is_clear(world, from, enemy.center())
		):
			best = enemy
			best_match = similarity
	return best


static func is_clear(world: World3D, from: Vector3, to: Vector3) -> bool:
	var query := PhysicsRayQueryParameters3D.create(from, to, Layers.WORLD)
	return world.direct_space_state.intersect_ray(query).is_empty()
