class_name MarketBlock
extends VillageBlock
## Рынок: лавки под навесами и гирлянды фонарей над проходом.

## Навесы: алые и синие.
const CLOTHS: Array[Color] = [Color(0.42, 0.05, 0.06), Color(0.06, 0.12, 0.34)]


func build(kit: CityKit, center: Vector3) -> void:
	for side: float in [-1.0, 1.0]:
		_house(kit, center + Vector3(6.6 * side, 0, -6.4))
		for i in 3:
			_stall(kit, center + Vector3(6.6 * side, 0, 1.0 + i * 3.9), side)
	for i in 4:
		_garland(kit, center + Vector3(0, 4.6, 0.5 + i * 3.4))
	_drifts(kit, center, 3)


func _stall(kit: CityKit, at: Vector3, side: float) -> void:
	var wood := SnowProps.timber(kit)
	var dye := kit.rng.randi() % CLOTHS.size()
	var cloth := kit.flat("cloth%d" % dye, CLOTHS[dye], 0.95)
	kit.box(at + Vector3.UP * 0.5, Vector3(3.4, 1.0, 2.0), wood)
	for x: float in [-1.6, 1.6]:
		for z: float in [-0.95, 0.95]:
			kit.box(at + Vector3(x, 1.3, z), Vector3(0.14, 2.6, 0.14), wood, false)
	var tilt := Vector3(0, 0, 0.2 * side)
	kit.box(at + Vector3.UP * 2.75, Vector3(4.2, 0.12, 3.0), cloth, true, tilt)
	kit.box(at + Vector3.UP * 2.85, Vector3(4.0, 0.12, 2.8), SnowProps.snow(kit), false, tilt)
	for i in 4:
		kit.sphere(
			at + Vector3(-1.2 + i * 0.8, 1.15, 0.2),
			Vector3.ONE * 0.42,
			kit.flat("fruit%d" % (i % 2), [Color(0.8, 0.3, 0.05), Color(0.6, 0.05, 0.05)][i % 2])
		)
	SnowProps.paper_lantern(kit, at + Vector3(-1.9 * side, 2.2, 0.0), 0.45)


func _garland(kit: CityKit, at: Vector3) -> void:
	for i in 7:
		var share := i / 6.0 - 0.5
		SnowProps.paper_lantern(kit, at + Vector3(share * 9.0, 2.6 * share * share, 0), 0.42)
	kit.light(at, Color(1.0, 0.35, 0.15), 1.2, 8.0)
