class_name SwampBlock
extends GroveBlock
## Топь на четыре квартала: кувшинки держат вес, под водой светятся огни,
## из глубины хватают щупальца корней.

const HOLE := Vector2(50.0, 50.0)
const BOG := Color(0.1, 0.24, 0.08)


func span() -> Vector2i:
	return Vector2i(2, 2)


func open_points() -> Array[Vector3]:
	return [Vector3(27, 0.1, 0), Vector3(-27, 0.1, 0), Vector3(0, 0.1, 27), Vector3(0, 0.1, -27)]


func foundation(kit: CityKit, center: Vector3, street: String) -> void:
	var mud := kit.flat("bog_mud", Color(0.07, 0.07, 0.04), 0.9)
	Basin.dig(kit, center, Vector2(span()) * PITCH, HOLE, street, mud)


func ground(_kit: CityKit, _center: Vector3) -> void:
	pass


func build(kit: CityKit, center: Vector3) -> void:
	Basin.fill(kit, center, HOLE, kit.ground("bog", CityKit.Ground.WATER, BOG))
	kit.attach(WaterPool.new().spread(center, HOLE))
	var reed := kit.sway("reed", Color(0.08, 0.13, 0.04), Color(0.35, 0.36, 0.14))
	for i in 90:
		var turn := kit.rng.randf() * TAU
		var away := kit.rng.randf_range(17.0, 24.0)
		var at := center + Vector3(cos(turn), 0, sin(turn)) * away + Vector3.DOWN * 0.7
		kit.stalk(at, kit.rng.randf_range(2.0, 3.4), reed)
	var pad := kit.flat("lily", Color(0.09, 0.27, 0.1), 0.5)
	for i in 18:
		var turn := i * 2.4
		var at := center + Vector3(cos(turn), 0, sin(turn)) * (4.0 + sqrt(i) * 4.4)
		var size := kit.rng.randf_range(1.2, 2.3)
		kit.cylinder(at + Vector3.DOWN * 0.1, size, 0.2, pad)
		if i % 3 == 0:
			for k in 6:
				var petal := Vector3(cos(TAU * k / 6.0), 0, sin(TAU * k / 6.0)) * 0.3
				kit.sphere(
					at + petal + Vector3.UP * 0.25,
					Vector3(0.4, 0.5, 0.4),
					GroveProps.shine(kit, 1, 1.6)
				)
	for i in 9:
		var turn := TAU * i / 9.0 + 0.2
		var at := center + Vector3(cos(turn), 0, sin(turn)) * (18.0 + (i % 2) * 5.0)
		CityProps.tree(kit, at + Vector3.DOWN * 0.8, kit.rng.randf_range(8.0, 12.0))
	for i in 4:
		var turn := TAU * i / 4.0 + 0.6
		var at := center + Vector3(cos(turn), 0, sin(turn)) * 12.0 + Vector3.DOWN
		kit.attach(Tentacle.create(at, 9.0, Color(0.1, 0.13, 0.05)))
		kit.light(at + Vector3.UP * 3.0, GroveProps.GLOWS[i % 3], 3.4, 18.0)
	_toad(kit, center)
	for side: float in [-1.0, 1.0]:
		PortProps.pier(kit, center + Vector3(0, 0, 17.0 * side), Vector2(3.0, 17.0))


## Каменная жаба посреди топи. На темечке у неё источник.
func _toad(kit: CityKit, at: Vector3) -> void:
	var stone := kit.flat("toad_stone", Color(0.17, 0.24, 0.16), 0.85)
	var eye := kit.glow("toad_eye", Color(1.0, 0.75, 0.1), 4.0)
	kit.sphere(at + Vector3(0, 1.8, 0), Vector3(10.0, 6.6, 10.0), stone)
	kit.sphere(at + Vector3(0, 4.0, 2.4), Vector3(8.0, 4.4, 6.0), stone)
	kit.box(at + Vector3(0, 2.9, 0), Vector3(6.4, 6.4, 6.4), stone)
	kit.box(
		at + Vector3(0, 3.6, 5.1),
		Vector3(5.4, 0.18, 0.7),
		kit.flat("socket", Color(0.01, 0.0, 0.0)),
		false
	)
	for side: float in [-1.0, 1.0]:
		kit.sphere(at + Vector3(2.7 * side, 5.9, 3.0), Vector3.ONE * 2.0, stone)
		kit.sphere(at + Vector3(2.8 * side, 6.1, 3.7), Vector3(1.4, 1.2, 1.0), eye)
		kit.sphere(at + Vector3(4.6 * side, 0.6, 3.0), Vector3(3.0, 3.4, 4.4), stone)
		kit.ramp(
			at + Vector3(2.8 * side, -0.6, -13.0), at + Vector3(1.6 * side, 6.1, -3.0), 2.2, stone
		)
	kit.attach(BloodSpring.create(at + Vector3(0, 6.24, 0), 2.2))
	kit.light(at + Vector3(0, 5.4, 8.0), Color(1.0, 0.75, 0.2), 3.4, 14.0)
