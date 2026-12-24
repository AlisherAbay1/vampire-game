class_name SnowBlock
extends CityBlock
## Общее для кварталов снежной деревни: снег под ногами и каменные фонари.


func ground(kit: CityKit, center: Vector3) -> void:
	_pave(kit, center, kit.ground("snow_ground", CityKit.Ground.SNOW, SnowProps.SNOW))


func lamp(kit: CityKit, at: Vector3) -> void:
	SnowProps.stone_lantern(kit, at)


func _drifts(kit: CityKit, center: Vector3, count: int) -> void:
	for i in count:
		var side := (SIZE * 0.5 - 1.6) * (1.0 if kit.rng.randf() < 0.5 else -1.0)
		var at := Vector3(side, 0, kit.rng.randf_range(-9, 9))
		if kit.rng.randf() < 0.5:
			at = Vector3(at.z, 0, at.x)
		kit.sphere(
			center + at,
			Vector3(kit.rng.randf_range(1.5, 3.0), 0.7, kit.rng.randf_range(1.5, 3.0)),
			SnowProps.snow(kit)
		)
