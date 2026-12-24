class_name Targeting
## Поиск врагов вокруг точки. Общий для когтей, способностей и снарядов.

static var _enemies: Array[Enemy] = []
static var _moment := Vector2i(-1, -1)


## Список общий на весь шаг игры: его запрашивает каждый враг и каждый снаряд. Менять нельзя.
## Между шагом физики и отрисовкой удалённые враги исчезают из памяти, поэтому у них разные списки.
static func all(tree: SceneTree) -> Array[Enemy]:
	var step := int(Engine.is_in_physics_frame())
	var moment := Vector2i(Engine.get_physics_frames(), Engine.get_process_frames() * 2 + step)
	if moment != _moment or _enemies.size() != tree.get_node_count_in_group(&"enemies"):
		_moment = moment
		_enemies = []
		_enemies.assign(tree.get_nodes_in_group(&"enemies"))
	return _enemies


## Воскрешённые слуги вампира.
static func thralls(tree: SceneTree) -> Array[Enemy]:
	var list: Array[Enemy] = []
	list.assign(tree.get_nodes_in_group(Allegiance.THRALLS))
	return list


## Кого задевает удар: монстров либо вампира вместе со слугами.
static func victims(tree: SceneTree, monsters: bool) -> Array[Actor]:
	var list: Array[Actor] = []
	if monsters:
		list.assign(all(tree))
	else:
		list.assign(thralls(tree))
		list.append(tree.get_first_node_in_group(&"player") as Player)
	return list


## Враги, чей край не дальше reach от точки.
static func in_radius(tree: SceneTree, point: Vector3, reach: float) -> Array[Enemy]:
	var found: Array[Enemy] = []
	for enemy in all(tree):
		if enemy.gap_to(point) <= reach:
			found.append(enemy)
	return found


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
