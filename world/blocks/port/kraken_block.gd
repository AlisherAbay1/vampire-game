class_name KrakenBlock
extends PortBlock
## Затопленный док на четыре квартала: кракен держит обломки корабля и бьёт щупальцами.

const HOLE := Vector2(48.0, 48.0)
const HIDE := Color(0.27, 0.07, 0.17)


func span() -> Vector2i:
	return Vector2i(2, 2)


func open_points() -> Array[Vector3]:
	return [Vector3(27, 0.1, 0), Vector3(-27, 0.1, 0), Vector3(0, 0.1, 27), Vector3(0, 0.1, -27)]


func foundation(kit: CityKit, center: Vector3, street: String) -> void:
	Basin.dig(kit, center, Vector2(span()) * PITCH, HOLE, street, PortProps.concrete(kit))


func ground(_kit: CityKit, _center: Vector3) -> void:
	pass


func build(kit: CityKit, center: Vector3) -> void:
	_flood(kit, center, HOLE)
	_beast(kit, center)
	for i in 7:
		var turn := TAU * i / 7.0 + 0.3
		var at := center + Vector3(cos(turn), 0, sin(turn)) * (11.0 + (i % 2) * 5.0)
		kit.attach(Tentacle.create(at + Vector3.DOWN, 11.0 + (i % 3) * 2.5, HIDE))
	PortProps.pier(kit, center + Vector3(0, 0, 18.0), Vector2(5.0, 14.0))
	PortProps.pier(kit, center + Vector3(-18.0, 0, 0), Vector2(14.0, 5.0))
	PortProps.pier(kit, center + Vector3(18.0, 0, -8.0), Vector2(14.0, 4.0))
	_wreck(kit, center + Vector3(12.0, 0, 12.0))
	for i in 10:
		var turn := i * 2.4
		var float_at := center + Vector3(cos(turn), -0.2, sin(turn)) * (14.0 + i)
		var plank := Vector3(2.4, 0.16, 0.5)
		kit.box(float_at, plank, PortProps.wood(kit), false, Vector3(0, turn, 0.06))


## Голова с горящими глазами над водой.
func _beast(kit: CityKit, at: Vector3) -> void:
	var hide := kit.flat("kraken", HIDE, 0.18)
	var eye := kit.glow("kraken_eye", Color(1.0, 0.8, 0.1), 4.0)
	var dark := kit.flat("socket", Color(0.01, 0.0, 0.0), 1.0)
	kit.sphere(at + Vector3(0, 2.4, -1.0), Vector3(9.0, 9.5, 10.0), hide)
	kit.sphere(at + Vector3(0, 6.2, -3.6), Vector3(7.0, 8.0, 7.6), hide)
	kit.wall(at + Vector3(0, 3.0, -1.0), Vector3(6.6, 7.4, 7.4))
	for side: float in [-1.0, 1.0]:
		kit.sphere(at + Vector3(2.6 * side, 3.2, 2.9), Vector3(2.3, 2.0, 1.5), eye)
		kit.box(at + Vector3(2.6 * side, 3.2, 3.6), Vector3(1.5, 0.4, 0.4), dark, false)
		kit.sphere(at + Vector3(2.6 * side, 4.3, 2.7), Vector3(3.0, 1.1, 2.0), hide)
	kit.light(at + Vector3(0, 3.4, 7.0), Color(1.0, 0.8, 0.2), 4.0, 16.0)


func _wreck(kit: CityKit, at: Vector3) -> void:
	var wood := PortProps.wood(kit)
	for i in 6:
		for side: float in [-1.0, 1.0]:
			var root := at + Vector3(-5.0 + i * 1.9, -0.8, 0.6 * side)
			var bend := root + Vector3(0.2, 2.0, 2.2 * side)
			kit.beam(root, bend, 0.2, wood)
			if i % 3:
				kit.beam(bend, bend + Vector3(0.1, 2.2, 0.4 * side), 0.16, wood)
	kit.beam(at + Vector3(-6.5, -0.4, 0), at + Vector3(6.5, 0.4, 0), 0.4, wood)
	kit.beam(at + Vector3(1.0, 0, 0), at + Vector3(4.0, 9.0, 2.0), 0.32, wood)
