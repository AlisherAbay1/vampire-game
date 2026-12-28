class_name DesertProps
## Предметы пустыни: колонны, обелиски, пальмы, статуи и огни.

const SANDSTONE := Color(0.5, 0.34, 0.21)
const GOLD := Color(0.8, 0.52, 0.14)
const FLAME := Color(1.0, 0.55, 0.15)
const LAPIS := Color(0.05, 0.16, 0.42)
const CLOTHS: Array[Color] = [Color(0.45, 0.07, 0.06), Color(0.06, 0.24, 0.32)]


static func stone(kit: CityKit) -> String:
	return kit.flat("sandstone", SANDSTONE, 0.95)


## Кладка из больших блоков: пирамида, пилоны и стены.
static func masonry(kit: CityKit) -> String:
	return kit.masonry("sandstone_blocks", Color(0.47, 0.33, 0.21))


static func dark_stone(kit: CityKit) -> String:
	return kit.flat("sandstone_dark", Color(0.3, 0.19, 0.13), 0.95)


static func gold(kit: CityKit) -> String:
	return kit.flat("pharaoh_gold", GOLD, 0.3, 0.85)


static func lapis(kit: CityKit) -> String:
	return kit.flat("lapis", LAPIS, 0.4, 0.2)


static func runes(kit: CityKit) -> String:
	return kit.glow("hieroglyph", Color(0.2, 0.95, 0.85), 2.6)


static func sand(kit: CityKit) -> String:
	return kit.ground("sand", CityKit.Ground.SAND, Color(0.56, 0.4, 0.27))


## Крашеное полотно для навесов и шатров.
static func cloth(kit: CityKit) -> String:
	var dye := kit.rng.randi() % CLOTHS.size()
	return kit.flat("awning%d" % dye, CLOTHS[dye], 0.95)


static func torch(kit: CityKit, at: Vector3, height := 2.2) -> void:
	kit.cylinder(at + Vector3.UP * height * 0.5, 0.1, height, dark_stone(kit))
	kit.cone(at + Vector3.UP * height, 0.5, 0.7, gold(kit), Vector3(PI, 0, 0))
	var fire := kit.glow("torch", FLAME, 4.5)
	kit.cone(at + Vector3.UP * (height + 0.75), 0.32, 1.1, fire)
	kit.cone(at + Vector3(0.14, height + 0.6, 0.1), 0.2, 0.8, fire)
	kit.light(at + Vector3.UP * (height + 0.9), FLAME, 3.6, 15.0)


static func obelisk(kit: CityKit, at: Vector3, height: float) -> void:
	var wide := height * 0.1
	kit.box(at + Vector3.UP * 0.5, Vector3(wide * 2.2, 1.0, wide * 2.2), stone(kit))
	kit.box(at + Vector3.UP * height * 0.5, Vector3(wide * 1.25, height, wide * 1.25), stone(kit))
	kit.pyramid(at + Vector3.UP * (height + wide * 0.7), wide * 0.9, wide * 1.4, gold(kit))
	for turn in 4:
		for i in int(height / 1.5):
			glyph(kit, at + Vector3.UP * (2.0 + i * 1.2), PI * 0.5 * turn, wide * 0.63, 0.5)


## Светящийся знак на стене: пара черт, точка или глаз. away: расстояние от at до стены.
static func glyph(kit: CityKit, at: Vector3, turn: float, away: float, size: float) -> void:
	var spin := Basis.from_euler(Vector3(0, turn, 0))
	var angles := Vector3(0, turn, 0)
	var middle := at + spin * Vector3(0, 0, away)
	match kit.rng.randi() % 4:
		0:
			for side: float in [-0.25, 0.25]:
				var bar := middle + spin * Vector3(side * size, 0, 0)
				kit.box(bar, Vector3(0.14, 0.9, 0.05) * size, runes(kit), false, angles)
		1:
			kit.box(middle, Vector3(0.9, 0.14, 0.05) * size, runes(kit), false, angles)
			var foot := middle + Vector3.DOWN * size * 0.25
			kit.box(foot, Vector3(0.14, 0.5, 0.05) * size, runes(kit), false, angles)
		2:
			kit.sphere(middle, Vector3(0.75, 0.4, 0.1) * size, runes(kit), angles)
		3:
			kit.cone(middle, 0.35 * size, 0.8 * size, runes(kit))


## Колонна с капителью в виде лотоса.
static func column(kit: CityKit, at: Vector3, radius: float, height: float) -> void:
	kit.cylinder(at + Vector3.UP * 0.25, radius * 1.5, 0.5, stone(kit), false)
	kit.cylinder(at + Vector3.UP * height * 0.5, radius, height, stone(kit))
	for level: float in [0.18, 0.55, 0.8]:
		var band := lapis(kit) if level > 0.5 else gold(kit)
		kit.cylinder(at + Vector3.UP * height * level, radius * 1.06, 0.4, band, false)
	kit.cone(
		at + Vector3.UP * (height - 0.5), radius * 1.9, 1.9, dark_stone(kit), Vector3(PI, 0, 0)
	)
	kit.box(at + Vector3.UP * (height + 0.4), Vector3(3.0, 0.6, 3.0) * radius, stone(kit), false)


static func palm(kit: CityKit, at: Vector3, height: float) -> void:
	var bark := kit.flat("palm_bark", Color(0.24, 0.15, 0.09), 0.95)
	var leaf := kit.flat("palm_leaf", Color(0.13, 0.27, 0.1), 0.7)
	var lean := Vector3(kit.rng.randf_range(-1, 1), 0, kit.rng.randf_range(-1, 1)) * height * 0.12
	var from := at
	for i in 5:
		var share := (i + 1) / 5.0
		var to := at + lean * share * share + Vector3.UP * height * share
		kit.beam(from, to, 0.27 - i * 0.025, bark)
		from = to
	kit.wall(at + Vector3.UP * height * 0.4, Vector3(0.4, height * 0.8, 0.4))
	for i in 9:
		var turn := TAU * i / 9.0 + kit.rng.randf_range(-0.2, 0.2)
		var out := Vector3(cos(turn), 0, sin(turn))
		var bend := from + out * height * 0.2 + Vector3.UP * height * 0.09
		var tip := from + out * height * 0.42 + Vector3.DOWN * height * 0.1
		for part: Array in [[from, bend, 0.6], [bend, tip, 0.42]]:
			var root: Vector3 = part[0]
			var end: Vector3 = part[1]
			var size := Vector3(part[2], 0.07, root.distance_to(end) + 0.2)
			kit.box((root + end) * 0.5, size, leaf, false, Basis.looking_at(end - root).get_euler())
	kit.sphere(from + Vector3.DOWN * 0.3, Vector3.ONE * 0.5, bark)


static func pot(kit: CityKit, at: Vector3, size: float) -> void:
	var clay := kit.flat("clay", Color(0.42, 0.19, 0.1), 0.85)
	kit.sphere(at + Vector3.UP * size * 0.45, Vector3(0.8, 0.9, 0.8) * size, clay)
	kit.cylinder(at + Vector3.UP * size * 0.95, size * 0.2, size * 0.35, clay, false)


## Сидящий страж с головой шакала.
static func jackal(kit: CityKit, at: Vector3, turn: float, size: float) -> void:
	var skin := kit.flat("jackal", Color(0.05, 0.045, 0.06), 0.35, 0.3)
	var spin := Basis.from_euler(Vector3(0, turn, 0))
	var angles := Vector3(0, turn, 0)
	kit.box(at + Vector3.UP * 0.3 * size, Vector3(1.5, 0.6, 2.0) * size, stone(kit), true, angles)
	kit.box(
		at + spin * Vector3(0, 1.1, -0.45) * size,
		Vector3(1.1, 1.0, 0.9) * size,
		stone(kit),
		true,
		angles
	)
	kit.box(
		at + spin * Vector3(0, 2.0, -0.4) * size, Vector3(0.9, 1.3, 0.55) * size, skin, true, angles
	)
	kit.box(
		at + spin * Vector3(0, 2.55, -0.38) * size,
		Vector3(1.05, 0.22, 0.65) * size,
		gold(kit),
		false,
		angles
	)
	kit.sphere(at + spin * Vector3(0, 3.05, -0.35) * size, Vector3(0.62, 0.72, 0.68) * size, skin)
	kit.box(
		at + spin * Vector3(0, 2.97, 0.12) * size,
		Vector3(0.28, 0.26, 0.62) * size,
		skin,
		false,
		angles
	)
	var eye := kit.glow("jackal_eye", Color(0.2, 0.95, 0.85), 4.0)
	for side: float in [-1.0, 1.0]:
		kit.cone(at + spin * Vector3(0.2 * side, 3.65, -0.4) * size, 0.13 * size, 0.7 * size, skin)
		kit.sphere(
			at + spin * Vector3(0.16 * side, 3.12, -0.03) * size, Vector3.ONE * 0.11 * size, eye
		)
		kit.box(
			at + spin * Vector3(0.55 * side, 1.95, -0.2) * size,
			Vector3(0.24, 1.1, 0.3) * size,
			skin,
			false,
			angles
		)
		kit.box(
			at + spin * Vector3(0.32 * side, 0.95, 0.5) * size,
			Vector3(0.34, 1.0, 0.36) * size,
			skin,
			false,
			angles
		)
