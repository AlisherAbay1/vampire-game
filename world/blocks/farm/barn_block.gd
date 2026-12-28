class_name BarnBlock
extends FarmBlock
## Красный амбар с воротами насквозь, сеновалом и силосной башней.

const WIDE := 13.0
const LONG := 19.0
const TALL := 6.0


func build(kit: CityKit, center: Vector3) -> void:
	var at := center + Vector3(-3.4, 0, 0)
	var red := FarmProps.red(kit)
	var white := FarmProps.white(kit)
	for side: float in [-1.0, 1.0]:
		var wall := at + Vector3(WIDE * 0.5 * side, TALL * 0.5, 0)
		kit.box(wall, Vector3(0.4, TALL, LONG), red)
		for i in 5:
			var board := wall + Vector3(0.22 * side, 0, -LONG * 0.4 + i * LONG * 0.2)
			kit.box(board, Vector3(0.06, TALL, 0.2), white, false)
		_front(kit, at + Vector3(0, 0, LONG * 0.5 * side), side, red, white)
	_roof(kit, at + Vector3.UP * TALL)
	kit.box(at + Vector3(0, 3.6, -4.8), Vector3(WIDE - 0.8, 0.3, 8.8), FarmProps.wood(kit))
	kit.ramp(at + Vector3(-4.6, 0, 6.4), at + Vector3(-4.6, 3.75, -0.5), 2.0, FarmProps.wood(kit))
	for i in 7:
		var spot := Vector3(kit.rng.randf_range(-4.5, 4.5), 3.75, kit.rng.randf_range(-8.0, -3.0))
		FarmProps.bale(kit, at + spot, kit.rng.randf() * PI)
	kit.mound(at + Vector3(4.0, 0, 5.0), Vector3(4.4, 1.7, 5.0), FarmProps.hay(kit))
	kit.light(at + Vector3(0, 3.2, 3.0), FarmProps.FIRE, 3.4, 14.0)
	_silo(kit, center + Vector3(7.8, 0, -5.0))
	FarmProps.bale(kit, center + Vector3(8.4, 0, 4.0), 0.3)
	FarmProps.bale(kit, center + Vector3(8.0, 0, 6.6), 1.2)
	FarmProps.pumpkin(kit, center + Vector3(6.4, 0, 9.4), 1.3)


## Торец с открытыми воротами и круглым окном.
func _front(kit: CityKit, at: Vector3, side: float, red: String, white: String) -> void:
	for wing: float in [-1.0, 1.0]:
		kit.box(at + Vector3(4.5 * wing, TALL * 0.5, 0), Vector3(4.0, TALL, 0.4), red)
		var door := at + Vector3(3.6 * wing, 2.0, 1.3 * side)
		var swung := Vector3(0, 1.2 * wing * side, 0)
		kit.box(door, Vector3(2.6, 4.0, 0.16), red, false, swung)
		for tilt: float in [-0.95, 0.95]:
			var plank := Vector3(0, swung.y, tilt)
			kit.box(door, Vector3(4.4, 0.2, 0.22), white, false, plank)
	kit.box(at + Vector3.UP * (TALL - 0.8), Vector3(5.4, 1.6, 0.4), red)
	kit.box(at + Vector3(0, 7.7, 0), Vector3(8.6, 3.4, 0.4), red)
	kit.disc(at + Vector3(0, 8.0, 0.24 * side), 1.1, 0.1, white, PI * 0.5)
	kit.disc(
		at + Vector3(0, 8.0, 0.3 * side),
		0.85,
		0.1,
		kit.glow("barn_window", FarmProps.FIRE),
		PI * 0.5
	)


## Ломаная крыша: крутые скаты внизу, пологие наверху.
func _roof(kit: CityKit, at: Vector3) -> void:
	var tiles := kit.flat("shingle", Color(0.13, 0.1, 0.1), 0.95)
	var half := WIDE * 0.5 + 0.5
	for side: float in [-1.0, 1.0]:
		var eave := Vector3(half * side, -0.3, 0)
		var knee := Vector3(half * 0.62 * side, 3.4, 0)
		for part: Array in [[eave, knee], [knee, Vector3(0, 5.2, 0)]]:
			var from: Vector3 = part[0]
			var to: Vector3 = part[1]
			var way := to - from
			var angles := Vector3(0, 0, atan2(way.y, way.x))
			var size := Vector3(way.length() + 0.25, 0.3, LONG + 1.4)
			kit.box(at + (from + to) * 0.5, size, tiles, true, angles)


func _silo(kit: CityKit, at: Vector3) -> void:
	var tin := FarmProps.tin(kit)
	kit.cylinder(at + Vector3.UP * 7.0, 2.8, 14.0, tin)
	kit.sphere(at + Vector3.UP * 14.0, Vector3(5.6, 4.4, 5.6), FarmProps.red(kit))
	for i in 6:
		kit.cylinder(at + Vector3.UP * (1.5 + i * 2.3), 2.88, 0.18, FarmProps.white(kit), false)
