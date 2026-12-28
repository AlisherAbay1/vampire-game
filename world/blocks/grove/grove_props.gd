class_name GroveProps
## Предметы леса: кривые деревья, грибы-великаны, папоротники, кристаллы и камни с рунами.

const TEAL := Color(0.2, 1.0, 0.8)
const PURPLE := Color(0.75, 0.3, 1.0)
const AMBER := Color(1.0, 0.62, 0.2)
const GLOWS: Array[Color] = [TEAL, PURPLE, AMBER]
const LAUNCH := 20.0


static func bark(kit: CityKit) -> String:
	return kit.flat("grove_bark", Color(0.13, 0.095, 0.085), 0.95)


static func moss(kit: CityKit) -> String:
	return kit.ground("grove_moss", CityKit.Ground.MOSS, Color(0.085, 0.17, 0.09))


static func leaves(kit: CityKit, index: int) -> String:
	var colors: Array[Color] = [
		Color(0.05, 0.2, 0.15), Color(0.14, 0.09, 0.24), Color(0.06, 0.15, 0.22)
	]
	return kit.foliage("grove_leaves%d" % (index % 3), colors[index % 3])


static func shine(kit: CityKit, index: int, energy := 2.6) -> String:
	return kit.glow("grove_glow%d" % (index % 3), GLOWS[index % 3], energy)


## Кривое дерево: ствол из колен, корни и шапка листвы.
static func tree(kit: CityKit, at: Vector3, height: float, girth := 0.0) -> void:
	var rng := kit.rng
	var wide := girth if girth > 0.0 else height * 0.055
	var from := at
	for i in 4:
		var sway := Vector3(rng.randf_range(-1, 1), 0, rng.randf_range(-1, 1)) * height * 0.07
		var to := from + Vector3.UP * height * 0.2 + sway
		kit.beam(from, to, wide * (1.0 - i * 0.18), bark(kit))
		kit.sphere(to, Vector3.ONE * wide * (1.9 - i * 0.36), bark(kit))
		from = to
	kit.wall(at + Vector3.UP * height * 0.3, Vector3(wide * 1.7, height * 0.6, wide * 1.7))
	for i in 5:
		var turn := TAU * i / 5.0 + rng.randf()
		var out := Vector3(cos(turn), 0, sin(turn))
		kit.beam(at + Vector3.UP * wide * 1.4, at + out * wide * 3.4, wide * 0.42, bark(kit))
	var crown := leaves(kit, rng.randi())
	for i in 4:
		var turn := TAU * i / 4.0 + rng.randf()
		var spread := Vector3(cos(turn), rng.randf_range(-0.3, 0.3), sin(turn)) * height * 0.19
		var size := height * rng.randf_range(0.36, 0.5)
		kit.sphere(from + spread, Vector3(size, size * 0.7, size), crown)


## Светящиеся грибы у земли.
static func buttons(kit: CityKit, at: Vector3, count: int, color: int) -> void:
	var stem := kit.flat("grove_stem", Color(0.5, 0.47, 0.42), 0.8)
	for i in count:
		var turn := i * 2.4
		var spot := at + Vector3(cos(turn), 0, sin(turn)) * sqrt(i) * 0.34
		var height := kit.rng.randf_range(0.25, 0.75)
		kit.beam(spot, spot + Vector3.UP * height, 0.05, stem)
		kit.sphere(spot + Vector3.UP * height, Vector3(0.42, 0.26, 0.42), shine(kit, color))


## Гриб-великан. Упругая шляпка подбрасывает того, кто на неё упал.
static func mushroom(kit: CityKit, at: Vector3, height: float, radius: float, color: int) -> void:
	var stem := kit.flat("grove_stem", Color(0.5, 0.47, 0.42), 0.8)
	var girth := radius * 0.24
	var lean := Vector3(kit.rng.randf_range(-0.6, 0.6), 0, kit.rng.randf_range(-0.6, 0.6))
	var top := at + Vector3.UP * height
	kit.beam(at + lean, top, girth, stem)
	kit.cone(at + lean * 0.7 + Vector3.UP * 0.8, girth * 1.7, 1.8, stem)
	kit.wall(at + lean * 0.5 + Vector3.UP * height * 0.5, Vector3(girth * 1.6, height, girth * 1.6))
	var cap := Node3D.new()
	cap.position = top
	var part := kit.moving(cap)
	var skins: Array[Color] = [
		Color(0.06, 0.28, 0.3), Color(0.3, 0.07, 0.36), Color(0.42, 0.12, 0.05)
	]
	var skin := kit.flat("grove_cap%d" % (color % 3), skins[color % 3], 0.35)
	var dome := radius * 0.62
	part.sphere(Vector3.ZERO, Vector3(radius * 2.0, dome * 2.0, radius * 2.0), skin)
	var gills := Vector3.DOWN * dome * 0.32
	part.sphere(gills, Vector3(radius * 1.8, dome * 1.6, radius * 1.8), shine(kit, color, 1.5))
	for i in 9:
		var turn := i * 2.4
		var away := sqrt((i + 0.4) / 9.0) * 0.86
		var spot := Vector3(
			cos(turn) * away * radius, dome * sqrt(1.0 - away * away), sin(turn) * away * radius
		)
		var size := radius * kit.rng.randf_range(0.14, 0.3)
		part.sphere(spot, Vector3(size, size * 0.5, size), shine(kit, color))
	part.finish()
	kit.cylinder(top + Vector3.UP * dome * 0.4, radius * 0.72, dome * 0.8, skin)
	kit.light(top + Vector3.DOWN * dome, GLOWS[color % 3], 3.0, radius * 3.0 + 4.0)
	kit.attach(Springboard.create(top + Vector3.UP * dome * 0.82, radius * 0.7, LAUNCH, cap))


static func ferns(kit: CityKit, center: Vector3, reach: float, count: int) -> void:
	var leaf := kit.sway("fern", Color(0.04, 0.16, 0.08), Color(0.16, 0.42, 0.22))
	for i in count:
		var spot := Vector3(kit.rng.randf_range(-1, 1), 0, kit.rng.randf_range(-1, 1)) * reach
		kit.stalk(center + spot, kit.rng.randf_range(0.7, 1.7), leaf)


static func crystal(kit: CityKit, at: Vector3, height: float, lean: Vector3, color: int) -> void:
	var skin := kit.flat(
		"grove_crystal%d" % (color % 3), GLOWS[color % 3].darkened(0.35), 0.08, 0.1, 0.32
	)
	var girth := height * 0.13
	var angles := Vector3(lean.z, kit.rng.randf() * TAU, -lean.x)
	var up := Basis.from_euler(angles) * Vector3.UP
	kit.box(
		at + up * height * 0.36, Vector3(girth, height * 0.72, girth) * 1.35, skin, true, angles
	)
	kit.cone(at + up * height * 0.86, girth * 0.95, height * 0.3, skin, angles)


## Стоячий камень с горящими рунами, лицом вдоль turn.
static func rune_stone(kit: CityKit, at: Vector3, turn: float, height: float, color: int) -> void:
	var stone := kit.flat("grove_stone", Color(0.2, 0.22, 0.23), 0.9)
	var angles := Vector3(kit.rng.randf_range(-0.06, 0.06), turn, kit.rng.randf_range(-0.07, 0.07))
	var spin := Basis.from_euler(angles)
	kit.box(at + Vector3.UP * height * 0.5, Vector3(1.7, height, 0.9), stone, true, angles)
	kit.sphere(
		at + Vector3(0, height, 0),
		Vector3(1.8, 0.7, 1.1),
		kit.flat("grove_turf", Color(0.08, 0.2, 0.08), 1.0)
	)
	for i in 3:
		var rune := at + spin * Vector3(0, height * (0.35 + i * 0.2), 0.47)
		var glow := shine(kit, color)
		kit.box(rune, Vector3(0.1, 0.55, 0.06), glow, false, angles)
		for side: float in [-1.0, 1.0]:
			var tilt := angles + Vector3(0, 0, side * (0.6 + i * 0.4))
			kit.box(
				rune + spin * Vector3(0.16 * side, 0.1, 0),
				Vector3(0.09, 0.4, 0.06),
				glow,
				false,
				tilt
			)
