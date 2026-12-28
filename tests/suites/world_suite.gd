extends LocationSuite
## Алый город.


func run() -> void:
	await super()
	_tower_is_solid()


## Небоскрёб нельзя пролететь насквозь ни на какой высоте.
func _tower_is_solid() -> void:
	var space := player.get_world_3d().direct_space_state
	for height: float in [10.0, 25.0, 40.0]:
		var to := block_center("T") + Vector3.UP * height
		var query := PhysicsRayQueryParameters3D.create(to + Vector3.RIGHT * 30.0, to, Layers.WORLD)
		check("небоскрёб твёрдый на %d м" % height, not space.intersect_ray(query).is_empty())


func views() -> Dictionary[String, Array]:
	return {
		"boulevard": [Vector3(0, 0, 14), Vector3(0, 10, -60)],
		"castle": [Vector3(14, 0, -122), Vector3(0, 18, -144)],
		"tower": [Vector3(90, 0, -84), Vector3(72, 28, -108)],
		"arena": [block_center("A") + Vector3(0, 0, 26), block_center("A")],
		"canal": [block_center("W") + Vector3(-40, 0, 14), block_center("W") + Vector3(40, 1, 0)],
		"clock": [block_center("L") + Vector3(-14, 0, 20), block_center("L") + Vector3(0, 16, 0)],
	}
