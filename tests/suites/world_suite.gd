extends LocationSuite
## Алый город.


func run() -> void:
	await super()
	_tower_is_solid()


## Небоскрёб нельзя пролететь насквозь ни на какой высоте.
func _tower_is_solid() -> void:
	var space := player.get_world_3d().direct_space_state
	for height: float in [10.0, 25.0, 40.0]:
		var to := Vector3(72, height, -72)
		var query := PhysicsRayQueryParameters3D.create(to + Vector3.RIGHT * 30.0, to, Layers.WORLD)
		check("небоскрёб твёрдый на %d м" % height, not space.intersect_ray(query).is_empty())


func views() -> Dictionary[String, Array]:
	return {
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
