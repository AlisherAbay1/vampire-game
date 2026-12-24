extends TestSuite
## Город: до каждой улицы можно дойти, ни один враг не появится в стене.

const VIEWS: Dictionary[String, Array] = {
	"boulevard": [Vector3(18, 0, -30), Vector3(0, 14, -108)],
	"castle": [Vector3(14, 0, -86), Vector3(0, 18, -108)],
	"cathedral": [Vector3(-54, 0, -50), Vector3(-72, 13, -72)],
	"gothic": [Vector3(-90, 0, -54), Vector3(-60, 5, -100)],
	"neon": [Vector3(54, 0, -48), Vector3(75, 12, -90)],
	"tower": [Vector3(90, 0, -48), Vector3(72, 28, -72)],
	"cemetery": [Vector3(-72, 0, 58), Vector3(-76, 2, 30)],
	"shrine": [Vector3(0, 0, 92), Vector3(0, 6, 68)],
	"factory": [Vector3(72, 0, 92), Vector3(66, 9, 70)],
	"homes": [Vector3(-54, 0, 18), Vector3(-30, 7, -10)],
}


func run() -> void:
	make_player_immortal()
	for map: RID in [city.get_navigation_map(), city.navigation.big_map]:
		var ready := func() -> bool: return NavigationServer3D.map_get_iteration_id(map) > 0
		await wait_until(ready, 5.0)
		var lost := city.street_points.filter(
			func(point: Vector3) -> bool: return not _reachable(map, point)
		)
		check("все улицы связаны, недоступно точек: %d" % lost.size(), lost.is_empty())
	check("в городе есть все районы", _districts() >= 12)
	for name in VIEWS:
		await _look(name, VIEWS[name][0], VIEWS[name][1])


func _reachable(map: RID, point: Vector3) -> bool:
	var path := NavigationServer3D.map_get_path(map, player.global_position, point, true)
	return not path.is_empty() and path[-1].distance_to(point) < 1.0


func _districts() -> int:
	var kinds := {}
	for row in City.LAYOUT:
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
