class_name CanalBlock
extends CityBlock
## Старый канал через три квартала: набережная, горбатые мосты и лодки в чёрной воде.

const WATER := Color(0.1, 0.09, 0.2)
const HOLE := Vector2(92.0, 11.0)
const BRIDGES: Array[float] = [-36.0, 0.0, 36.0]


func span() -> Vector2i:
	return Vector2i(3, 1)


func open_points() -> Array[Vector3]:
	var points: Array[Vector3] = []
	for x: float in [-27.0, -9.0, 9.0, 27.0]:
		for z: float in [-9.0, 9.0]:
			points.append(Vector3(x, 0.1, z))
	return points


func foundation(kit: CityKit, center: Vector3, street: String) -> void:
	var stone := kit.ground("cobbles", CityKit.Ground.COBBLES, Color(0.19, 0.17, 0.2))
	Basin.dig(kit, center, Vector2(span()) * PITCH, HOLE, street, stone)


func ground(kit: CityKit, center: Vector3) -> void:
	var stone := kit.ground("cobbles", CityKit.Ground.COBBLES, Color(0.19, 0.17, 0.2))
	for side: float in [-1.0, 1.0]:
		kit.box(center + Vector3(0, 0.02, 8.7 * side), Vector3(area().x, 0.04, 6.4), stone, false)


func build(kit: CityKit, center: Vector3) -> void:
	Basin.fill(kit, center, HOLE, kit.ground("canal", CityKit.Ground.WATER, WATER))
	kit.attach(WaterPool.new().spread(center, HOLE))
	var stone := kit.flat("stone", Color(0.3, 0.28, 0.33))
	for x in BRIDGES:
		_bridge(kit, center + Vector3(x, 0, 0), stone)
	for i in 23:
		var x := -44.0 + i * 4.0
		if BRIDGES.any(func(bridge: float) -> bool: return absf(bridge - x) < 4.0):
			continue
		for side: float in [-1.0, 1.0]:
			var post := center + Vector3(x, 0, 6.0 * side)
			kit.box(post + Vector3.UP * 0.45, Vector3(0.5, 0.9, 0.5), stone, false)
			kit.sphere(post + Vector3.UP * 1.05, Vector3.ONE * 0.46, stone)
	for x: float in [-22.0, -13.0, 17.0, 25.0]:
		_boat(kit, center + Vector3(x, -0.05, kit.rng.randf_range(-2.0, 2.0)))
	for x: float in [-45.0, -18.0, 18.0, 45.0]:
		for side: float in [-1.0, 1.0]:
			CityProps.lamp(kit, center + Vector3(x, 0, 7.4 * side))


func _bridge(kit: CityKit, at: Vector3, stone: String) -> void:
	var rise := 1.5
	for side: float in [-1.0, 1.0]:
		kit.ramp(at + Vector3(0, 0, 8.4 * side), at + Vector3(0, rise, 2.8 * side), 5.0, stone, 0.5)
		for rail: float in [-2.4, 2.4]:
			kit.ramp(
				at + Vector3(rail, 0.9, 8.4 * side),
				at + Vector3(rail, rise + 0.9, 2.8 * side),
				0.35,
				stone,
				0.9
			)
	kit.box(at + Vector3.UP * (rise - 0.25), Vector3(5.0, 0.5, 5.7), stone)
	for rail: float in [-2.4, 2.4]:
		kit.box(at + Vector3(rail, rise + 0.45, 0), Vector3(0.35, 0.9, 5.7), stone)
		kit.arch(at + Vector3(rail, -0.6, 0), 2.6, 0.6, stone, PI * 0.5)


func _boat(kit: CityKit, at: Vector3) -> void:
	var wood := kit.flat("wood", Color(0.22, 0.13, 0.08), 0.8)
	var turn := kit.rng.randf_range(-0.4, 0.4)
	CityProps.boat(kit, at, turn, wood, 5.0)
	var lamp := at + Basis(Vector3.UP, turn) * Vector3(2.2, 1.0, 0)
	kit.sphere(lamp, Vector3.ONE * 0.3, kit.glow("lantern", Color(1.0, 0.6, 0.25)))
