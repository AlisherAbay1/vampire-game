class_name PyramidBlock
extends DesertBlock
## Великая пирамида на девять кварталов. Насквозь идёт коридор с гробницей царя,
## а по лестницам с боков можно взойти к золотой вершине.

const HALF := 42.0
const STEPS := 10
const RISE := 3.6
const CORRIDOR := 4.0
const CHAMBER := 9.0
## Столько нижних ступеней прорезает коридор.
const HOLLOW := 2


func span() -> Vector2i:
	return Vector2i(3, 3)


func open_points() -> Array[Vector3]:
	var points: Array[Vector3] = []
	for along: float in [-36.0, -22.0, 0.0, 22.0, 36.0]:
		points.append(Vector3(2.5, 0.1, along))
		for side: float in [-1.0, 1.0]:
			# Посередине боковых сторон лестница, там точка отходит дальше.
			points.append(Vector3((45.0 if along != 0.0 else 50.0) * side, 0.1, along))
			points.append(Vector3(along, 0.1, 45.0 * side))
	return points


func build(kit: CityKit, center: Vector3) -> void:
	var stone := DesertProps.masonry(kit)
	var trim := DesertProps.dark_stone(kit)
	for i in STEPS:
		var half := HALF * (1.0 - float(i) / (STEPS + 0.6))
		var level := center + Vector3.UP * (i + 0.5) * RISE
		if i < HOLLOW:
			_hollow_step(kit, level, half, stone)
		else:
			kit.box(level, Vector3(half * 2, RISE, half * 2), stone)
		var edge := level + Vector3.UP * (RISE * 0.5 - 0.2)
		for side: float in [-1.0, 1.0]:
			var wide := half * 2 + 0.3
			kit.box(edge + Vector3(half * side, 0, 0), Vector3(0.3, 0.4, wide), trim, false)
			kit.box(edge + Vector3(0, 0, half * side), Vector3(wide, 0.4, 0.3), trim, false)
	_summit(kit, center + Vector3.UP * STEPS * RISE)
	for side: float in [-1.0, 1.0]:
		var foot := center + Vector3((HALF + 5.0) * side, 0, 0)
		var top := center + Vector3(3.4 * side, STEPS * RISE, 0)
		kit.stairs(foot, top, 7.0, trim, 0.6)
		for edge: float in [-4.2, 4.2]:
			DesertProps.jackal(kit, foot + Vector3(0.5 * side, 0, edge * 1.5), PI * 0.5 * side, 1.7)
		_portal(kit, center + Vector3(0, 0, HALF * side), side)
	_tomb(kit, center)


## Ступень с прорезанным коридором и залом посередине.
func _hollow_step(kit: CityKit, level: Vector3, half: float, stone: String) -> void:
	for side: float in [-1.0, 1.0]:
		var wide := half - CHAMBER
		var wing := level + Vector3((CHAMBER + wide * 0.5) * side, 0, 0)
		kit.box(wing, Vector3(wide, RISE, half * 2), stone)
		for end: float in [-1.0, 1.0]:
			var deep := half - CHAMBER
			var at := Vector3((CORRIDOR + CHAMBER) * 0.5 * side, 0, (CHAMBER + deep * 0.5) * end)
			kit.box(level + at, Vector3(CHAMBER - CORRIDOR, RISE, deep), stone)


## Ворота с пилонами у входа в коридор.
func _portal(kit: CityKit, at: Vector3, side: float) -> void:
	var stone := DesertProps.masonry(kit)
	for wing: float in [-1.0, 1.0]:
		var pylon := at + Vector3(7.4 * wing, 0, 1.6 * side)
		kit.box(pylon + Vector3.UP * 6.0, Vector3(6.4, 12.0, 4.0), stone)
		kit.box(pylon + Vector3.UP * 12.2, Vector3(7.0, 0.6, 4.6), DesertProps.gold(kit), false)
		for row in 5:
			for column in 3:
				var spot := pylon + Vector3(-1.7 + column * 1.7, 2.6 + row * 2.0, 0)
				DesertProps.glyph(kit, spot, 0.0 if side > 0.0 else PI, 2.03, 1.1)
		DesertProps.torch(kit, at + Vector3(3.2 * wing, 0, 5.0 * side), 3.0)
	kit.box(at + Vector3(0, 9.0, 1.6 * side), Vector3(8.6, 3.4, 3.4), stone)
	var wings := at + Vector3(0, 9.2, 3.4 * side)
	kit.sphere(wings, Vector3(2.0, 2.0, 0.5), DesertProps.runes(kit))
	kit.box(wings, Vector3(7.6, 0.7, 0.3), DesertProps.gold(kit), false)


func _tomb(kit: CityKit, center: Vector3) -> void:
	var gold := DesertProps.gold(kit)
	var stone := DesertProps.dark_stone(kit)
	kit.attach(BloodSpring.create(center + Vector3(5.4, 0.42, 0), 2.2))
	kit.cylinder(center + Vector3(5.4, 0.2, 0), 2.6, 0.4, stone, false)
	var coffin := center + Vector3(-5.6, 0, 0)
	kit.box(coffin + Vector3.UP * 0.6, Vector3(3.0, 1.2, 5.4), stone)
	kit.box(coffin + Vector3.UP * 1.5, Vector3(1.7, 0.7, 3.6), gold)
	kit.sphere(coffin + Vector3(0, 1.75, -2.0), Vector3(1.3, 0.9, 1.5), gold)
	kit.box(coffin + Vector3(0, 1.9, 0.2), Vector3(1.2, 0.12, 2.4), DesertProps.lapis(kit), false)
	kit.light(coffin + Vector3(1.5, 4.0, 0), Color(1.0, 0.72, 0.3), 5.0, 16.0)
	for side: float in [-1.0, 1.0]:
		for end: float in [-1.0, 1.0]:
			DesertProps.torch(kit, center + Vector3(6.0 * side, 0, 7.6 * end))
			DesertProps.column(kit, center + Vector3(8.0 * side, 0, 8.0 * end), 0.7, 6.4)
		for i in 5:
			var along := 12.0 + i * 6.6
			for wall: float in [-1.0, 1.0]:
				var spot := center + Vector3(0, 2.6, along * side)
				DesertProps.glyph(kit, spot, PI * 0.5 * wall, -CORRIDOR + 0.04, 1.4)
			if i % 2 == 0:
				DesertProps.torch(kit, center + Vector3(3.3, 0, along * side))
	for i in 40:
		var turn := kit.rng.randf() * TAU
		var heap := coffin + Vector3(cos(turn) * 2.6, 0.05, sin(turn) * 3.8)
		kit.sphere(heap, Vector3(0.5, 0.3, 0.5) * kit.rng.randf_range(0.6, 1.6), gold)


## Золотая вершина парит над площадкой, под ней око.
func _summit(kit: CityKit, at: Vector3) -> void:
	var gold := DesertProps.gold(kit)
	var tip := Spinner.create(at + Vector3.UP * 8.4, Vector3(0, 0.35, 0))
	var part := kit.moving(tip)
	part.pyramid(Vector3.ZERO, 4.4, 5.0, gold)
	part.finish()
	kit.sphere(at + Vector3.UP * 4.4, Vector3(2.4, 1.3, 2.4), DesertProps.runes(kit))
	kit.light(at + Vector3.UP * 4.0, Color(0.2, 0.95, 0.85), 8.0, 40.0)
	for x: float in [-1.0, 1.0]:
		for z: float in [-1.0, 1.0]:
			DesertProps.obelisk(kit, at + Vector3(2.9 * x, 0, 2.9 * z), 3.4)
