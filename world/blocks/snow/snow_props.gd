class_name SnowProps
## Предметы снежной деревни.

const TIMBER := Color(0.13, 0.075, 0.055)
const SNOW := Color(0.72, 0.79, 0.9)


static func snow(kit: CityKit) -> String:
	return kit.flat("snow", SNOW, 0.92)


static func timber(kit: CityKit) -> String:
	return kit.flat("timber", TIMBER, 0.85)


static func pine(kit: CityKit, at: Vector3, height: float) -> void:
	var needles := kit.foliage("pine", Color(0.05, 0.13, 0.12))
	kit.cylinder(at + Vector3.UP * height * 0.15, height * 0.035, height * 0.3, timber(kit))
	for i in 4:
		var share := i / 4.0
		var radius := height * 0.26 * (1.0 - share * 0.75)
		var level := at + Vector3.UP * height * (0.3 + share * 0.58)
		kit.cone(level, radius, height * 0.3, needles)
		kit.cone(level + Vector3.UP * height * 0.035, radius * 0.86, height * 0.24, snow(kit))


static func stone_lantern(kit: CityKit, at: Vector3, color := Color(1.0, 0.62, 0.3)) -> void:
	var stone := kit.flat("stone", Color(0.3, 0.28, 0.33))
	kit.cylinder(at + Vector3.UP * 0.12, 0.42, 0.24, stone, false)
	kit.cylinder(at + Vector3.UP * 0.75, 0.17, 1.2, stone)
	kit.box(
		at + Vector3.UP * 1.65,
		Vector3(0.5, 0.5, 0.5),
		kit.glow("paper_%s" % color.to_html(), color, 1.3),
		false
	)
	kit.pyramid(at + Vector3.UP * 2.1, 0.62, 0.45, stone)
	kit.pyramid(at + Vector3.UP * 2.2, 0.56, 0.4, snow(kit))
	kit.light(at + Vector3.UP * 2.0, color, 2.6, 13.0)


## Красный бумажный фонарь.
static func paper_lantern(kit: CityKit, at: Vector3, size := 0.5) -> void:
	kit.sphere(
		at, Vector3(size, size * 1.35, size), kit.glow("red_lantern", Color(1.0, 0.16, 0.06), 2.4)
	)
	kit.cylinder(at + Vector3.UP * size * 0.68, size * 0.22, 0.08, timber(kit), false)
	kit.cylinder(at + Vector3.DOWN * size * 0.68, size * 0.22, 0.08, timber(kit), false)


## Стены из белой штукатурки в тёмных балках со светящимися окнами.
static func timber_walls(kit: CityKit, at: Vector3, size: Vector3, solid := true) -> void:
	var plaster := kit.flat("plaster", Color(0.42, 0.38, 0.35), 0.95)
	var paper := kit.glow("shoji", Color(1.0, 0.6, 0.28), 1.1)
	var wood := timber(kit)
	kit.box(at + Vector3.UP * size.y * 0.5, size, plaster, solid)
	for turn in 4:
		var spin := Basis.from_euler(Vector3(0, turn * PI * 0.5, 0))
		var wide := size.x if turn % 2 == 0 else size.z
		var deep := size.z if turn % 2 == 0 else size.x
		var angles := Vector3(0, turn * PI * 0.5, 0)
		var face := deep * 0.5 + 0.03
		for k in 5:
			var post := spin * Vector3(wide * (k / 4.0 - 0.5), size.y * 0.5, face)
			kit.box(at + post, Vector3(0.22, size.y, 0.18), wood, false, angles)
		for level: float in [0.04, 0.62, 0.97]:
			var rail := spin * Vector3(0, size.y * level, face)
			kit.box(at + rail, Vector3(wide, 0.2, 0.2), wood, false, angles)
		for k: float in [-0.375, 0.125, 0.375]:
			if kit.rng.randf() < 0.75:
				var window := spin * Vector3(wide * k, size.y * 0.33, face)
				kit.box(at + window, Vector3(wide * 0.2, size.y * 0.5, 0.06), paper, false, angles)
				var bar := spin * Vector3(wide * k, size.y * 0.33, face + 0.04)
				kit.box(at + bar, Vector3(0.06, size.y * 0.5, 0.05), wood, false, angles)


## Ярус с загнутыми краями и снегом поверх черепицы. Возвращает высоту яруса.
static func tiered_roof(kit: CityKit, at: Vector3, width: float, height: float) -> float:
	var tiles := kit.flat("snow_tiles", Color(0.07, 0.09, 0.13), 0.6)
	var radius := width * 0.5 * sqrt(2.0) * 1.28
	kit.box(at + Vector3.UP * 0.1, Vector3(width * 1.3, 0.2, width * 1.3), timber(kit), false)
	kit.pyramid(at + Vector3.UP * (0.15 + height * 0.5), radius, height, tiles)
	kit.pyramid(at + Vector3.UP * (0.42 + height * 0.5), radius * 0.86, height * 0.92, snow(kit))
	for x: float in [-1.0, 1.0]:
		for z: float in [-1.0, 1.0]:
			var corner := at + Vector3(x, 0, z) * width * 0.63
			kit.beam(corner, corner + Vector3(x * 0.7, 0.75, z * 0.7), 0.1, tiles)
			paper_lantern(kit, corner + Vector3.DOWN * 0.45, 0.36)
	return height


static func torii(kit: CityKit, at: Vector3, scale := 1.0, turn := 0.0) -> void:
	var red := kit.flat("lacquer", Color(0.55, 0.06, 0.05), 0.45)
	var spin := Basis.from_euler(Vector3(0, turn, 0))
	var angles := Vector3(0, turn, 0)
	for side: float in [-1.0, 1.0]:
		kit.cylinder(
			at + spin * Vector3(2.6 * side, 2.7, 0) * scale, 0.28 * scale, 5.4 * scale, red
		)
	kit.box(
		at + spin * Vector3(0, 5.6, 0) * scale, Vector3(7.2, 0.45, 0.7) * scale, red, true, angles
	)
	kit.box(
		at + spin * Vector3(0, 5.95, 0) * scale,
		Vector3(7.6, 0.25, 0.9) * scale,
		snow(kit),
		false,
		angles
	)
	kit.box(
		at + spin * Vector3(0, 4.4, 0) * scale, Vector3(6.4, 0.32, 0.32) * scale, red, false, angles
	)
