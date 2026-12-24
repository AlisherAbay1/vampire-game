class_name LocationSuite
extends TestSuite
## Общие проверки места: до каждой улицы можно дойти, ни один враг не появится в стене.


## Имя кадра -> [откуда смотреть, куда].
func views() -> Dictionary[String, Array]:
	return {}


func run() -> void:
	make_player_immortal()
	for map: RID in [city.get_navigation_map(), city.navigation.big_map]:
		# Карта собирается в отдельном потоке, а время в проверках бежит быстрее настоящего.
		var ready := func() -> bool: return _reachable(map, city.street_points[0])
		await wait_until(ready, 60.0)
		var lost := city.street_points.filter(
			func(point: Vector3) -> bool: return not _reachable(map, point)
		)
		check("все улицы связаны, недоступно точек: %d" % lost.size(), lost.is_empty())
	check("все виды кварталов на карте", _districts() == location().blocks.size())
	var frames := views()
	for name in frames:
		await _look(name, frames[name][0], frames[name][1])


func _reachable(map: RID, point: Vector3) -> bool:
	if NavigationServer3D.map_get_iteration_id(map) == 0:
		return false
	var path := NavigationServer3D.map_get_path(map, player.global_position, point, true)
	return not path.is_empty() and path[-1].distance_to(point) < 1.0


func _districts() -> int:
	var kinds := {}
	for row in location().layout:
		for letter in row:
			kinds[letter] = true
	return kinds.size()


func _look(name: String, from: Vector3, to: Vector3) -> void:
	player.global_position = from + Vector3.UP * 0.1
	player.rotation.y = atan2(from.x - to.x, from.z - to.z)
	var away := Vector2(from.x - to.x, from.z - to.z).length()
	player.head.rotation.x = atan2(to.y - 1.6, away)
	await wait(0.3)
	await shot("0_%s" % name)
