class_name ParkBlock
extends CityBlock
## Парк: деревья, дорожки и пруд или беседка.


func ground(kit: CityKit, center: Vector3) -> void:
	_pave(kit, center, kit.ground("grass", CityKit.Ground.GRASS, Color(0.07, 0.12, 0.07)))
	var path := kit.ground("cobbles", CityKit.Ground.COBBLES, Color(0.19, 0.17, 0.2))
	kit.box(center + Vector3(0, 0.05, 0), Vector3(4, 0.04, SIZE), path, false)
	kit.box(center + Vector3(0, 0.05, 0), Vector3(SIZE, 0.035, 4), path, false)


func build(kit: CityKit, center: Vector3) -> void:
	var leaves := kit.foliage("leaves", Color(0.08, 0.17, 0.09))
	var red := kit.foliage("leaves_red", Color(0.32, 0.06, 0.08))
	for at in _corners(center):
		for i in 3:
			var turn := TAU * i / 3.0 + kit.rng.randf()
			var place := at + Vector3(cos(turn), 0, sin(turn)) * 2.6
			CityProps.tree(
				kit, place, kit.rng.randf_range(4.5, 7.5), red if kit.rng.randf() < 0.3 else leaves
			)
	for side: float in [-1.0, 1.0]:
		CityProps.bench(kit, center + Vector3(2.9 * side, 0, 6), -PI * 0.5 * side)
		CityProps.lamp(kit, center + Vector3(2.8 * side, 0, -6 * side), Color(0.7, 0.85, 1.0))
