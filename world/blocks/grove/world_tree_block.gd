class_name WorldTreeBlock
extends GroveBlock
## Древо на четыре квартала. Сквозь ствол идёт проход, по грибам-полкам
## можно взбежать на ветви, а под кроной спит источник.

const TRUNK := 8.4
const HEIGHT := 44.0
const PASSAGE := 5.0
const SHELVES := 26


func span() -> Vector2i:
	return Vector2i(2, 2)


func open_points() -> Array[Vector3]:
	var points: Array[Vector3] = []
	for i in 8:
		var turn := TAU * i / 8.0 + 0.4
		points.append(Vector3(cos(turn) * 23.0, 0.1, sin(turn) * 23.0))
	return points


func build(kit: CityKit, center: Vector3) -> void:
	var bark := GroveProps.bark(kit)
	_trunk(kit, center, bark)
	_roots(kit, center, bark)
	_shelves(kit, center)
	_crown(kit, center + Vector3.UP * HEIGHT, bark)
	kit.cylinder(
		center + Vector3.UP * 0.15, 2.4, 0.3, kit.flat("grove_stone", Color(0.2, 0.22, 0.23)), false
	)
	kit.attach(BloodSpring.create(center + Vector3.UP * 0.34, 2.1))
	kit.light(center + Vector3.UP * 4.0, GroveProps.TEAL, 5.0, 16.0)
	GroveProps.ferns(kit, center, 27.0, 60)
	for i in 8:
		var turn := TAU * i / 8.0 + 0.2
		var at := center + Vector3(cos(turn), 0, sin(turn)) * 25.0
		GroveProps.buttons(kit, at, 9, i)


## Ствол из складок коры. Внизу дупло с юга на север.
func _trunk(kit: CityKit, center: Vector3, bark: String) -> void:
	var side_wide := TRUNK - PASSAGE * 0.5
	for side: float in [-1.0, 1.0]:
		var wall := center + Vector3((PASSAGE * 0.5 + side_wide * 0.5) * side, 3.6, 0)
		kit.wall(wall, Vector3(side_wide, 7.2, TRUNK * 1.4))
	kit.wall(
		center + Vector3.UP * (7.0 + HEIGHT) * 0.5, Vector3(TRUNK * 1.7, HEIGHT - 7.0, TRUNK * 1.7)
	)
	kit.cylinder(center + Vector3.UP * (HEIGHT + 7.0) * 0.5, TRUNK * 0.9, HEIGHT - 7.0, bark, false)
	for i in 22:
		var turn := TAU * i / 22.0
		var out := Vector3(cos(turn), 0, sin(turn))
		var is_open := absf(out.x) * TRUNK < PASSAGE * 0.62
		var low := 7.0 if is_open else -0.4
		var foot := out * TRUNK * (0.94 if is_open else 1.12) + Vector3.UP * low
		var bend := out.rotated(Vector3.UP, 0.25) * TRUNK * 0.9 + Vector3.UP * 16.0
		var top := out.rotated(Vector3.UP, 0.7) * TRUNK * 0.82 + Vector3.UP * HEIGHT
		var girth := kit.rng.randf_range(1.0, 1.7)
		kit.beam(center + foot, center + bend, girth, bark)
		kit.beam(center + bend, center + top, girth * 0.85, bark)
		kit.sphere(center + bend, Vector3.ONE * girth * 1.95, bark)
	for i in 7:
		var turn := PI * (i + 0.5) / 7.0
		for side: float in [-1.0, 1.0]:
			var over := Vector3(
				cos(turn) * PASSAGE * 0.66, 4.2 + sin(turn) * 3.4, TRUNK * 1.02 * side
			)
			kit.sphere(center + over, Vector3.ONE * 1.9, bark)


func _roots(kit: CityKit, center: Vector3, bark: String) -> void:
	for i in 10:
		var turn := TAU * (i + 0.5) / 10.0
		var out := Vector3(cos(turn), 0, sin(turn))
		var from := center + out * TRUNK + Vector3.UP * 5.6
		var knee := center + out * 14.0 + Vector3.UP * kit.rng.randf_range(2.6, 4.4)
		var tip := center + out.rotated(Vector3.UP, 0.2) * kit.rng.randf_range(20.0, 24.0)
		if absf(out.x) * 14.0 < PASSAGE:
			continue
		kit.beam(from, knee, 1.3, bark)
		kit.sphere(knee, Vector3.ONE * 2.5, bark)
		kit.beam(knee, tip + Vector3.DOWN * 0.5, 1.0, bark)
		kit.ramp(tip, knee + Vector3.UP * 0.9, 1.5, bark, 1.4)
		kit.ramp(knee + Vector3.UP * 0.9, from + Vector3.UP * 0.9, 1.5, bark, 1.4)


## Полки-трутовики идут по спирали до самых ветвей.
func _shelves(kit: CityKit, center: Vector3) -> void:
	for i in SHELVES:
		var turn := 0.55 + i * 0.44
		var out := Vector3(cos(turn), 0, sin(turn))
		var at := center + out * (TRUNK * 1.14 + 1.4) + Vector3.UP * (5.0 + i * 1.15)
		var skin := kit.flat("shelf", Color(0.42, 0.22, 0.1), 0.6)
		kit.cylinder(at, 2.3, 0.4, skin)
		kit.sphere(at + Vector3.DOWN * 0.24, Vector3(4.4, 0.8, 4.4), GroveProps.shine(kit, 2, 0.9))
		if i % 5 == 0:
			kit.light(at + Vector3.DOWN * 1.2 + out, GroveProps.AMBER, 3.0, 12.0)


func _crown(kit: CityKit, top: Vector3, bark: String) -> void:
	var deck := top + Vector3.DOWN * 8.0
	for i in 9:
		var turn := TAU * i / 9.0
		var out := Vector3(cos(turn), 0, sin(turn))
		var tip := (
			deck
			+ out * kit.rng.randf_range(20.0, 26.0)
			+ Vector3.UP * kit.rng.randf_range(4.0, 9.0)
		)
		kit.beam(deck + out * 5.0, tip, 1.2, bark)
		kit.ramp(tip, deck + out * 6.0 + Vector3.UP * 0.8, 1.8, bark, 0.5)
		var leaf := GroveProps.leaves(kit, i)
		kit.sphere(tip + Vector3.UP * 3.0, Vector3(19.0, 11.0, 19.0), leaf)
		kit.sphere(tip + out * -8.0 + Vector3.UP * 9.0, Vector3(20.0, 12.0, 20.0), leaf)
		for k in 3:
			var hang := tip + Vector3(k * 2.0 - 2.0, -2.0, (k % 2) * 2.4)
			var drop := kit.rng.randf_range(4.0, 11.0)
			kit.beam(hang, hang + Vector3.DOWN * drop, 0.05, bark)
			kit.sphere(
				hang + Vector3.DOWN * drop, Vector3(0.9, 1.3, 0.9), GroveProps.shine(kit, i + k)
			)
	kit.sphere(top + Vector3.UP * 7.0, Vector3(34.0, 18.0, 34.0), GroveProps.leaves(kit, 0))
