class_name CemeteryBlock
extends CityBlock
## Кладбище за кованой оградой: могилы, склеп и мёртвые деревья.


func ground(kit: CityKit, center: Vector3) -> void:
	_pave(kit, center, kit.ground("dead_grass", CityKit.Ground.GRASS, Color(0.1, 0.1, 0.07)))


func build(kit: CityKit, center: Vector3) -> void:
	_fence_around(kit, center)
	_crypt(kit, center + Vector3(-6, 0, -6))
	for x in 5:
		for z in 4:
			var at := center + Vector3(-8.5 + x * 4.2, 0, -8.5 + z * 5.0)
			var near_path := absf(at.x - center.x) < 2.0 or absf(at.z - center.z) < 1.5
			var near_crypt := at.x < center.x - 1.0 and at.z < center.z - 1.0
			if not near_path and not near_crypt and kit.rng.randf() < 0.85:
				CityProps.gravestone(kit, at)
	CityProps.tree(kit, center + Vector3(8, 0, 9), 6.5)
	CityProps.tree(kit, center + Vector3(-9, 0, 5.5), 7.5)
	CityProps.statue(kit, center + Vector3(6.4, 0, -10), 0.0)
	kit.light(center + Vector3.UP * 3.0, Color(0.4, 0.85, 0.6), 1.6, 14.0)


func lamp_color() -> Color:
	return Color(0.5, 0.95, 0.7)


func _crypt(kit: CityKit, at: Vector3) -> void:
	var stone := kit.flat("grave", Color(0.27, 0.27, 0.31), 0.95)
	kit.box(at + Vector3.UP * 1.9, Vector3(5, 3.8, 6), stone)
	kit.gable(at + Vector3.UP * 4.7, Vector3(6, 1.9, 6.8), stone)
	for side: float in [-1.0, 1.0]:
		kit.cylinder(at + Vector3(1.7 * side, 1.9, 3.5), 0.3, 3.8, stone)
	kit.box(
		at + Vector3(0, 1.4, 3.02),
		Vector3(1.6, 2.8, 0.1),
		kit.glow("crypt", Color(0.15, 0.9, 0.45), 1.2),
		false
	)
	kit.light(at + Vector3(0, 1.8, 4.5), Color(0.2, 1.0, 0.5), 2.5, 8.0)
