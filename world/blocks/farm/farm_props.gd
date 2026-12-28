class_name FarmProps
## Предметы фермы: кукуруза, сено, пугала, тыквы, заборы и фонари.

const CORN := Color(0.17, 0.3, 0.08)
const FIRE := Color(1.0, 0.5, 0.08)


static func dirt(kit: CityKit) -> String:
	return kit.ground("farm_dirt", CityKit.Ground.DIRT, Color(0.24, 0.16, 0.1))


static func wood(kit: CityKit) -> String:
	return kit.flat("farm_wood", Color(0.25, 0.17, 0.11), 0.95)


static func red(kit: CityKit) -> String:
	return kit.flat("barn_red", Color(0.42, 0.06, 0.045), 0.9)


static func white(kit: CityKit) -> String:
	return kit.flat("barn_white", Color(0.62, 0.58, 0.5), 0.9)


static func hay(kit: CityKit) -> String:
	return kit.flat("hay", Color(0.6, 0.43, 0.14), 1.0)


static func tin(kit: CityKit) -> String:
	return kit.flat("tin", Color(0.4, 0.42, 0.45), 0.35, 0.7)


static func corn(kit: CityKit, at: Vector3, height := 2.9) -> void:
	kit.stalk(at, height, kit.sway("corn_leaves", CORN, Color(0.5, 0.4, 0.12)))
	if kit.rng.randf() < 0.3:
		var cob := at + Vector3(0.14, height * 0.45, 0.1)
		var gold := kit.flat("cob", CornFx.GOLD.darkened(0.15), 0.45)
		kit.sphere(cob, Vector3(0.16, 0.42, 0.16), gold, Vector3(0.3, 0, 0.3))


## Ряд кукурузы от точки к точке. Сплошной не пропускает.
static func corn_row(kit: CityKit, from: Vector3, to: Vector3, solid := false, gap := 0.72) -> void:
	var length := from.distance_to(to)
	var along := (to - from) / length
	var across := Vector3(along.z, 0, -along.x)
	for i in int(length / gap) + 1:
		var shift := across * (0.32 if i % 2 else -0.32) if solid else Vector3.ZERO
		var jitter := kit.rng.randf_range(-0.12, 0.12)
		corn(kit, from + along * (i * gap + jitter) + shift, kit.rng.randf_range(2.5, 3.3))
	if solid:
		var turn := Vector3(0, atan2(along.x, along.z), 0)
		kit.wall((from + to) * 0.5 + Vector3.UP * 2.0, Vector3(1.0, 4.0, length + 1.0), turn)


static func bale(kit: CityKit, at: Vector3, turn := 0.0) -> void:
	kit.disc(at + Vector3.UP * 0.9, 0.9, 1.5, hay(kit), turn)
	kit.wall(at + Vector3.UP * 0.85, Vector3(1.5, 1.7, 1.6), Vector3(0, turn, 0))


static func fence(kit: CityKit, from: Vector3, to: Vector3) -> void:
	var length := from.distance_to(to)
	var along := (to - from) / length
	var turn := Vector3(0, atan2(along.x, along.z), 0)
	for i in int(length / 2.2) + 1:
		var lean := Vector3(kit.rng.randf_range(-0.08, 0.08), turn.y, 0)
		var post := from + along * minf(i * 2.2, length)
		kit.box(post + Vector3.UP * 0.7, Vector3(0.16, 1.4, 0.16), wood(kit), false, lean)
	for level: float in [0.5, 1.05]:
		var rail := (from + to) * 0.5 + Vector3.UP * level
		kit.box(rail, Vector3(0.07, 0.16, length), wood(kit), false, turn)
	kit.wall((from + to) * 0.5 + Vector3.UP * 0.6, Vector3(0.2, 1.2, length), turn)


## Тыква с горящей ухмылкой. Смотрит вдоль turn.
static func pumpkin(kit: CityKit, at: Vector3, size: float, turn := 0.0, carved := true) -> void:
	var skin := kit.flat("pumpkin", Color(0.72, 0.24, 0.03), 0.55)
	var stem := kit.flat("pumpkin_stem", Color(0.17, 0.2, 0.07), 0.95)
	var middle := at + Vector3.UP * size * 0.4
	for i in 8:
		var angle := TAU * i / 8.0
		var out := Vector3(cos(angle), 0, sin(angle)) * size * 0.2
		kit.sphere(middle + out, Vector3(0.62, 0.8, 0.62) * size, skin)
	kit.beam(
		middle + Vector3.UP * size * 0.34,
		middle + Vector3(0.1, 0.62, 0.05) * size,
		size * 0.07,
		stem
	)
	if not carved:
		return
	var fire := kit.glow("pumpkin_fire", FIRE, 4.0)
	var spin := Basis.from_euler(Vector3(0, turn, 0))
	for side: float in [-1.0, 1.0]:
		var eye := middle + spin * Vector3(0.17 * side, 0.1, 0.465) * size
		kit.cone(eye, 0.09 * size, 0.17 * size, fire)
	for i in 5:
		var share := (i - 2) * 0.115
		var tooth := Vector3(share, -0.12 + absf(share) * 0.35, 0.5 - absf(share) * 0.16)
		kit.box(
			middle + spin * tooth * size,
			Vector3(0.1, 0.07 + 0.05 * (i % 2), 0.05) * size,
			fire,
			false,
			Vector3(0, turn, 0)
		)


static func scarecrow(kit: CityKit, at: Vector3, turn: float, size := 1.0) -> void:
	var coat := kit.flat("rags", Color(0.15, 0.12, 0.16), 1.0)
	var sack := kit.flat("sack", Color(0.46, 0.36, 0.22), 1.0)
	var spin := Basis.from_euler(Vector3(0, turn, 0))
	var angles := Vector3(0, turn, 0)
	kit.box(at + Vector3.UP * 1.3 * size, Vector3(0.14, 2.6, 0.14) * size, wood(kit), true)
	kit.box(
		at + Vector3.UP * 1.95 * size, Vector3(2.4, 0.12, 0.12) * size, wood(kit), false, angles
	)
	kit.cone(at + Vector3.UP * 1.45 * size, 0.55 * size, 1.7 * size, coat)
	kit.sphere(at + Vector3.UP * 2.55 * size, Vector3(0.62, 0.7, 0.6) * size, sack)
	kit.cylinder(at + Vector3.UP * 2.86 * size, 0.62 * size, 0.06 * size, coat, false)
	kit.cone(at + Vector3.UP * 3.2 * size, 0.32 * size, 0.75 * size, coat)
	var eyes := kit.glow("scare_eye", Color(1.0, 0.25, 0.05), 5.0)
	for side: float in [-1.0, 1.0]:
		var sleeve := at + spin * Vector3(0.75 * side, 1.82, 0) * size
		kit.box(sleeve, Vector3(1.0, 0.36, 0.3) * size, coat, false, angles)
		kit.sphere(
			at + spin * Vector3(1.32 * side, 1.9, 0) * size, Vector3.ONE * 0.3 * size, hay(kit)
		)
		kit.sphere(
			at + spin * Vector3(0.14 * side, 2.6, 0.27) * size, Vector3.ONE * 0.12 * size, eyes
		)


## Фонарь на столбе из жердей.
static func lamp(kit: CityKit, at: Vector3) -> void:
	kit.box(at + Vector3.UP * 1.7, Vector3(0.18, 3.4, 0.18), wood(kit))
	kit.box(at + Vector3(0.4, 3.3, 0), Vector3(1.1, 0.12, 0.12), wood(kit), false)
	pumpkin(kit, at + Vector3(0.85, 2.3, 0), 0.62)
	kit.light(at + Vector3(0.85, 2.7, 0.4), FIRE, 3.2, 14.0)


## Гирлянда из лампочек, провисающая между точками.
static func garland(kit: CityKit, from: Vector3, to: Vector3) -> void:
	var colors: Array[Color] = [Color(1.0, 0.75, 0.3), Color(1.0, 0.2, 0.15), Color(0.25, 0.9, 0.6)]
	var count := int(from.distance_to(to) / 0.8)
	for i in count + 1:
		var share := float(i) / count
		var sag := Vector3.DOWN * sin(share * PI) * from.distance_to(to) * 0.12
		var index := i % colors.size()
		var bulb := kit.glow("bulb%d" % index, colors[index], 3.5)
		kit.sphere(from.lerp(to, share) + sag, Vector3.ONE * 0.2, bulb)
