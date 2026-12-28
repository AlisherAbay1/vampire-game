class_name OnsenBlock
extends SnowBlock
## Горячие источники: каменные купели в пару, баня и купель с кровью, которая лечит.

const STEAM := Color(0.85, 0.9, 1.0)


func build(kit: CityKit, center: Vector3) -> void:
	_bath_house(kit, center + Vector3(0, 0, -7.6))
	var water := kit.ground("onsen", CityKit.Ground.WATER, Color(0.2, 0.55, 0.6))
	for pool: Array in [[Vector3(-6.0, 0, 2.6), 3.2], [Vector3(6.2, 0, 4.8), 2.6]]:
		var at: Vector3 = center + pool[0]
		_stones(kit, at, pool[1])
		kit.cylinder(at + Vector3.UP * 0.3, pool[1], 0.06, water, false)
		kit.attach(Steam.create(at + Vector3.UP * 0.6, pool[1], STEAM))
	var middle := center + Vector3(0, 0, 1.0)
	_stones(kit, middle, 2.3)
	kit.attach(BloodSpring.create(middle + Vector3.UP * 0.34, 2.2))
	kit.attach(Steam.create(middle + Vector3.UP * 0.7, 2.0, Color(1.0, 0.6, 0.62)))
	for side: float in [-1.0, 1.0]:
		SnowProps.stone_lantern(kit, center + Vector3(3.2 * side, 0, -2.6))
		SnowProps.pine(kit, center + Vector3(10.0 * side, 0, -1.5), 8.0)
	SnowProps.torii(kit, center + Vector3(0, 0, 9.8), 0.9)
	_drifts(kit, center, 5)


func _stones(kit: CityKit, at: Vector3, radius: float) -> void:
	var rock := kit.flat("onsen_rock", Color(0.17, 0.18, 0.22), 0.7)
	var count := int(radius * 5.0)
	for i in count:
		var turn := TAU * i / count
		var size := kit.rng.randf_range(0.9, 1.4)
		var place := at + Vector3(cos(turn), 0, sin(turn)) * (radius + 0.3)
		kit.sphere(place + Vector3.UP * 0.1, Vector3(size, size * 0.8, size), rock)
		if i % 3 == 0:
			var cap := Vector3(size * 0.8, size * 0.3, size * 0.8)
			kit.sphere(place + Vector3.UP * size * 0.4, cap, SnowProps.snow(kit))


func _bath_house(kit: CityKit, at: Vector3) -> void:
	SnowProps.timber_walls(kit, at, Vector3(14.0, 3.6, 5.6))
	var roof := Vector3(7.4, 3.0, 15.6)
	var turn := Vector3(0, PI * 0.5, 0)
	kit.gable(at + Vector3.UP * 5.1, roof, kit.flat("thatch", Color(0.15, 0.11, 0.08), 1.0), turn)
	kit.gable(at + Vector3.UP * 5.4, roof * Vector3(0.96, 0.98, 1.0), SnowProps.snow(kit), turn)
	var dye := kit.flat("cloth1", MarketBlock.CLOTHS[1], 0.95)
	for i in 4:
		kit.box(at + Vector3(-1.5 + i, 2.5, 2.95), Vector3(0.9, 1.2, 0.06), dye, false)
	for side: float in [-1.0, 1.0]:
		SnowProps.paper_lantern(kit, at + Vector3(2.8 * side, 2.6, 3.2), 0.6)
