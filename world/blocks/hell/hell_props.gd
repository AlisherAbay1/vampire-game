class_name HellProps
## Предметы преисподней.

const OBSIDIAN := Color(0.055, 0.04, 0.055)
const FIRE := Color(1.0, 0.32, 0.05)


static func rock(kit: CityKit) -> String:
	return kit.flat("obsidian", OBSIDIAN, 0.35, 0.2)


static func bone(kit: CityKit) -> String:
	return kit.flat("bone", Color(0.5, 0.42, 0.33), 0.8)


static func fire(kit: CityKit) -> String:
	return kit.glow("hellfire", FIRE, 4.0)


static func brick(kit: CityKit) -> String:
	return kit.flat("black_brick", Color(0.12, 0.075, 0.085), 0.75, 0.1)


## Ряд узких бойниц, за которыми горит огонь. Стена смотрит по normal.
static func slits(kit: CityKit, center: Vector3, normal: Vector3, wide: float, tall: float) -> void:
	var along := normal.cross(Vector3.UP)
	var count := int(wide / 1.9)
	for i in count:
		var at := center + along * (i - (count - 1) * 0.5) * 1.9 + normal * 0.02
		var size := along.abs() * 0.34 + Vector3.UP * tall + normal.abs() * 0.1
		kit.box(at, size, fire(kit), false)
		kit.box(at + Vector3.UP * tall * 0.62, size * Vector3(2.2, 0.16, 2.2), rock(kit), false)
		kit.box(
			at + along * 0.95, size * Vector3(1.4, 2.0, 1.4) + normal.abs() * 0.3, rock(kit), false
		)


## Чаша с огнём на витой ножке.
static func brazier(kit: CityKit, at: Vector3, height := 2.4) -> void:
	kit.cylinder(at + Vector3.UP * height * 0.5, 0.16, height, rock(kit))
	kit.cone(at + Vector3.UP * (height + 0.1), 0.75, 0.9, rock(kit), Vector3(PI, 0, 0))
	for i in 3:
		var turn := TAU * i / 3.0
		var out := Vector3(cos(turn), 0, sin(turn)) * 0.2
		kit.cone(at + out + Vector3.UP * (height + 0.95), 0.3, 1.1 + i * 0.25, fire(kit))
		var foot := at + out * 3.6
		kit.beam(foot, at + Vector3.UP * 0.7, 0.07, rock(kit))
	kit.light(at + Vector3.UP * (height + 1.0), FIRE, 4.0, 15.0)


## Обсидиановый клык с раскалёнными трещинами.
static func spire(kit: CityKit, at: Vector3, radius: float, height: float) -> void:
	var lean := Vector3(kit.rng.randf_range(-0.12, 0.12), 0, kit.rng.randf_range(-0.12, 0.12))
	kit.cone(at + Vector3.UP * height * 0.48, radius, height, rock(kit), lean)
	kit.wall(at + Vector3.UP * height * 0.3, Vector3(radius, height * 0.6, radius))
	for i in 3:
		var turn := kit.rng.randf() * TAU
		var side := Vector3(cos(turn), 0, sin(turn)) * radius * 0.8
		var tall := height * kit.rng.randf_range(0.25, 0.5)
		kit.cone(at + side + Vector3.UP * tall * 0.45, radius * 0.45, tall, rock(kit), side * 0.15)


static func skull(kit: CityKit, at: Vector3, size: float, turn := 0.0) -> void:
	var spin := Basis.from_euler(Vector3(0, turn, 0))
	var dark := kit.flat("socket", Color(0.01, 0.0, 0.0), 1.0)
	kit.sphere(at + Vector3.UP * size * 0.55, Vector3(0.95, 0.95, 1.1) * size, bone(kit))
	kit.box(
		at + spin * Vector3(0, 0.16, 0.38) * size,
		Vector3(0.52, 0.36, 0.4) * size,
		bone(kit),
		true,
		Vector3(0, turn, 0)
	)
	for side: float in [-1.0, 1.0]:
		var eye := spin * Vector3(0.21 * side, 0.52, 0.45) * size
		kit.sphere(at + eye, Vector3(0.28, 0.3, 0.22) * size, dark)
		kit.sphere(at + eye * 1.06, Vector3(0.1, 0.1, 0.1) * size, fire(kit))
		for i in 3:
			var tooth := spin * Vector3((0.05 + i * 0.075) * side, 0.02, 0.57) * size
			kit.box(at + tooth, Vector3(0.055, 0.14, 0.04) * size, bone(kit), false)


## Цепь из звеньев между точками.
static func chain(kit: CityKit, from: Vector3, to: Vector3) -> void:
	var iron := kit.flat("iron", Color(0.05, 0.05, 0.06), 0.5, 0.6)
	var count := int(from.distance_to(to) / 0.45)
	for i in count:
		var share := float(i) / count
		var sag := Vector3.DOWN * sin(share * PI) * 1.2
		kit.sphere(from.lerp(to, share) + sag, Vector3(0.2, 0.42, 0.2), iron)
