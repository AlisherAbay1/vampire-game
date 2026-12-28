class_name OasisBlock
extends DesertBlock
## Оазис на четыре квартала: озеро, пальмы, шатры кочевников и остров с источником.

const HOLE := Vector2(34.0, 30.0)


func span() -> Vector2i:
	return Vector2i(2, 2)


func open_points() -> Array[Vector3]:
	return [Vector3(23, 0.1, 0), Vector3(-23, 0.1, 0), Vector3(0, 0.1, 21), Vector3(0, 0.1, -21)]


func foundation(kit: CityKit, center: Vector3, street: String) -> void:
	Basin.dig(kit, center, Vector2(span()) * PITCH, HOLE, street, DesertProps.sand(kit))


func build(kit: CityKit, center: Vector3) -> void:
	var water := kit.ground("oasis", CityKit.Ground.WATER, Color(0.05, 0.36, 0.42))
	Basin.fill(kit, center, HOLE, water)
	kit.attach(WaterPool.new().spread(center, HOLE))
	kit.mound(center + Vector3.DOWN * 0.9, Vector3(13, 1.7, 12), DesertProps.sand(kit))
	kit.cylinder(center + Vector3.UP * 0.8, 2.6, 0.5, DesertProps.stone(kit), false)
	kit.attach(BloodSpring.create(center + Vector3.UP * 1.08, 2.3))
	for i in 18:
		var turn := TAU * i / 18.0 + kit.rng.randf_range(-0.1, 0.1)
		var at := center + Vector3(cos(turn) * 21.0, 0, sin(turn) * 18.6)
		DesertProps.palm(kit, at, kit.rng.randf_range(6.0, 11.0))
		var reed := kit.flat("reed", Color(0.22, 0.3, 0.1), 0.9)
		for k in 4:
			var root := (
				center + Vector3(cos(turn + k * 0.04) * 16.0, -0.6, sin(turn + k * 0.04) * 14)
			)
			kit.beam(root, root + Vector3(0.2, kit.rng.randf_range(1.6, 2.6), 0.1), 0.05, reed)
	for x: float in [-1.0, 1.0]:
		for z: float in [-1.0, 1.0]:
			_tent(kit, center + Vector3(24.0 * x, 0, 23.0 * z))
	for side: float in [-1.0, 1.0]:
		DesertProps.palm(kit, center + Vector3(3.6 * side, 0.5, 2.2), 8.0)


func _tent(kit: CityKit, at: Vector3) -> void:
	var cloth := DesertProps.cloth(kit)
	kit.pyramid(at + Vector3.UP * 3.6, 5.0, 3.2, cloth)
	kit.box(at + Vector3.UP * 1.0, Vector3(6.0, 2.0, 6.0), cloth)
	kit.box(at + Vector3.UP * 2.05, Vector3(7.2, 0.14, 7.2), DesertProps.gold(kit), false)
	DesertProps.pot(kit, at + Vector3(4.2, 0, 1.4), 1.1)
	kit.light(at + Vector3(0, 3.0, 0), DesertProps.FLAME, 1.5, 9.0)
