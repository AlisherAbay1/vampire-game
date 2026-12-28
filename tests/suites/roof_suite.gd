extends TestSuite
## Крыши: летуны и скалолазы достают вампира наверху, остальных там не бывает.

const ROOF_HUNTERS: Array[String] = [
	"gargoyle", "spider", "harpy", "ghoul", "hunter", "imp", "demon", "oni"
]

var _roof := Vector3.ZERO


func run() -> void:
	make_player_immortal()
	_roof = _find_roof()
	check("крыша найдена на высоте %.0f м" % _roof.y, _roof.y > 6.0)
	for id: String in ROOF_HUNTERS:
		await _check_hunter(id)
	await _check_spawner()


func _check_hunter(id: String) -> void:
	clear_enemies()
	_stand_on_roof()
	heal_player()
	var data := enemy_data(id)
	spawner.spawn(data, Vector3(18, 0.1, _roof.z))
	check("%s ранит на крыше" % data.title, await wait_until(is_player_hurt, 14.0))
	await shot("7_%s" % id)


func _check_spawner() -> void:
	clear_enemies()
	_stand_on_roof()
	session.kills = 60
	director.active = true
	director.pace.start_count = 14
	director.pace.spawn_interval = 0.1
	await wait(0.6)
	_stand_on_roof()
	await wait(9.0)
	var hunters := Targeting.all(tree).filter(
		func(enemy: Enemy) -> bool: return enemy.data.reaches_roofs()
	)
	var total := Targeting.all(tree).size()
	check("на крышу идут те, кто достанет: %d из %d" % [hunters.size(), total], hunters.size() > 6)


func _stand_on_roof() -> void:
	player.global_position = _roof + Vector3.UP * 0.1
	player.velocity = Vector3.ZERO


## Плоская крыша недалеко от улицы.
func _find_roof() -> Vector3:
	var space := player.get_world_3d().direct_space_state
	for z in range(-80, 80, 2):
		for x: float in [8.0, 10.0]:
			var from := Vector3(x, 60, z)
			var query := PhysicsRayQueryParameters3D.create(
				from, from + Vector3.DOWN * 60.0, Layers.WORLD
			)
			var hit := space.intersect_ray(query)
			if not hit.is_empty() and hit.normal.y > 0.99 and hit.position.y > 6.0:
				if hit.position.y < 25.0:
					return hit.position
	return Vector3.ZERO
