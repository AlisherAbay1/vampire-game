class_name CityProps
## Мелочи, которые оживляют улицы: деревья, скамейки, ограды, машины.


## Дерево из ствола, веток и кроны. Без кроны получается мёртвое.
static func tree(kit: CityKit, at: Vector3, height: float, crown := "") -> void:
	var rng := kit.rng
	var bark := kit.flat("bark", Color(0.12, 0.08, 0.075), 0.95)
	kit.cylinder(at + Vector3.UP * height * 0.25, 0.2, height * 0.5, bark)
	var fork := at + Vector3.UP * height * 0.48
	for i in 5:
		var turn := TAU * i / 5.0 + rng.randf_range(-0.4, 0.4)
		var reach := height * rng.randf_range(0.22, 0.36)
		var tip := (
			fork
			+ Vector3(cos(turn) * reach, height * rng.randf_range(0.2, 0.45), sin(turn) * reach)
		)
		kit.beam(fork, tip, 0.11, bark)
		if crown:
			kit.sphere(tip, Vector3.ONE * height * rng.randf_range(0.42, 0.6), crown)
		else:
			var twig := (
				tip
				+ Vector3(rng.randf_range(-1, 1), rng.randf_range(0.3, 1), rng.randf_range(-1, 1))
			)
			kit.beam(tip, twig, 0.05, bark)
			kit.beam(
				fork.lerp(tip, 0.6), twig + Vector3(rng.randf_range(-1, 1), -0.3, 0.8), 0.05, bark
			)


static func bench(kit: CityKit, at: Vector3, turn: float) -> void:
	var wood := kit.flat("wood", Color(0.22, 0.13, 0.08), 0.8)
	var iron := kit.flat("iron", Color(0.05, 0.05, 0.06), 0.5, 0.6)
	var angles := Vector3(0, turn, 0)
	var spin := Basis.from_euler(angles)
	kit.box(at + Vector3.UP * 0.5, Vector3(2.0, 0.1, 0.55), wood, true, angles)
	kit.box(at + spin * Vector3(0, 0.9, 0.27), Vector3(2.0, 0.5, 0.08), wood, false, angles)
	for side: float in [-0.8, 0.8]:
		kit.box(at + spin * Vector3(side, 0.25, 0), Vector3(0.1, 0.5, 0.5), iron, false, angles)


## Кованая ограда между двумя точками.
static func fence(kit: CityKit, from: Vector3, to: Vector3, height := 1.7) -> void:
	var iron := kit.flat("iron", Color(0.05, 0.05, 0.06), 0.5, 0.6)
	var length := from.distance_to(to)
	var turn := atan2(from.x - to.x, from.z - to.z)
	var angles := Vector3(0, turn, 0)
	var middle := (from + to) * 0.5
	kit.wall(middle + Vector3.UP * height * 0.5, Vector3(0.15, height, length), angles)
	for level: float in [0.25, 0.85]:
		kit.box(
			middle + Vector3.UP * height * level, Vector3(0.06, 0.06, length), iron, false, angles
		)
	for i in int(length / 0.45) + 1:
		var at := from.lerp(to, i * 0.45 / length)
		kit.box(at + Vector3.UP * height * 0.5, Vector3(0.05, height, 0.05), iron, false, angles)
		kit.cone(at + Vector3.UP * (height + 0.1), 0.06, 0.22, iron)


static func lamp(kit: CityKit, at: Vector3, color := Color(1.0, 0.68, 0.36)) -> void:
	var iron := kit.flat("iron", Color(0.05, 0.05, 0.06), 0.5, 0.6)
	var bulb := kit.glow("bulb_%s" % color.to_html(), color.lightened(0.25))
	kit.cylinder(at + Vector3.UP * 0.2, 0.26, 0.4, iron, false)
	kit.cylinder(at + Vector3.UP * 2.3, 0.08, 4.6, iron)
	kit.box(at + Vector3.UP * 4.65, Vector3(0.5, 0.08, 0.5), iron, false)
	kit.box(at + Vector3.UP * 4.95, Vector3(0.34, 0.5, 0.34), bulb, false)
	kit.pyramid(at + Vector3.UP * 5.4, 0.42, 0.4, iron)
	kit.light(at + Vector3.UP * 4.6, color, 3.4, 16.0)


static func car(kit: CityKit, at: Vector3, turn := 0.0) -> void:
	var colors: Array[Color] = [
		Color(0.4, 0.04, 0.05),
		Color(0.06, 0.12, 0.3),
		Color(0.35, 0.35, 0.38),
		Color(0.03, 0.03, 0.04),
		Color(0.4, 0.28, 0.06)
	]
	var index := kit.rng.randi() % colors.size()
	var paint := kit.flat("car%d" % index, colors[index], 0.22, 0.5)
	var glass := kit.flat("glass", Color(0.02, 0.03, 0.05), 0.08)
	var tire := kit.flat("tire", Color(0.02, 0.02, 0.02), 0.9)
	var front := kit.glow("headlight", Color(1.0, 0.93, 0.75), 3.0)
	var rear := kit.glow("taillight", Color(1.0, 0.06, 0.05), 3.0)
	var angles := Vector3(0, turn, 0)
	var spin := Basis.from_euler(angles)
	kit.wall(at + Vector3.UP * 0.75, Vector3(1.85, 1.5, 4.3), angles)
	kit.box(at + Vector3.UP * 0.62, Vector3(1.8, 0.5, 4.3), paint, false, angles)
	kit.box(at + spin * Vector3(0, 0.92, 1.45), Vector3(1.7, 0.12, 1.2), paint, false, angles)
	kit.box(at + spin * Vector3(0, 0.92, -1.35), Vector3(1.7, 0.12, 1.4), paint, false, angles)
	kit.box(at + spin * Vector3(0, 1.12, 0.1), Vector3(1.55, 0.5, 1.9), glass, false, angles)
	kit.box(at + spin * Vector3(0, 1.42, 0.12), Vector3(1.45, 0.1, 1.6), paint, false, angles)
	for x: float in [-1.0, 1.0]:
		for z: float in [-1.35, 1.35]:
			var wheel := at + spin * Vector3(0.82 * x, 0.35, z)
			kit.disc(wheel, 0.35, 0.24, tire, turn)
		kit.box(
			at + spin * Vector3(0.62 * x, 0.68, -2.15),
			Vector3(0.36, 0.16, 0.06),
			front,
			false,
			angles
		)
		kit.box(
			at + spin * Vector3(0.62 * x, 0.7, 2.15), Vector3(0.36, 0.14, 0.06), rear, false, angles
		)


static func gravestone(kit: CityKit, at: Vector3) -> void:
	var stone := kit.flat("grave", Color(0.27, 0.27, 0.31), 0.95)
	var lean := Vector3(kit.rng.randf_range(-0.12, 0.12), 0, kit.rng.randf_range(-0.12, 0.12))
	if kit.rng.randf() < 0.35:
		kit.box(at + Vector3.UP * 0.75, Vector3(0.2, 1.5, 0.2), stone, true, lean)
		kit.box(at + Vector3.UP * 1.05, Vector3(0.85, 0.2, 0.2), stone, false, lean)
	else:
		kit.box(at + Vector3.UP * 0.45, Vector3(0.75, 0.9, 0.22), stone, true, lean)
		kit.disc(at + Vector3.UP * 0.9, 0.375, 0.22, stone, PI * 0.5)
	var dirt := kit.flat("dirt", Color(0.11, 0.08, 0.07), 1.0)
	kit.sphere(at + Vector3(0, 0, 1.0), Vector3(0.9, 0.3, 1.8), dirt)


## Каменный ангел на постаменте.
static func statue(kit: CityKit, at: Vector3, turn: float) -> void:
	var stone := kit.flat("stone", Color(0.3, 0.28, 0.33))
	var spin := Basis.from_euler(Vector3(0, turn, 0))
	kit.box(at + Vector3.UP * 0.7, Vector3(1.3, 1.4, 1.3), stone)
	kit.box(at + Vector3.UP * 1.45, Vector3(1.55, 0.16, 1.55), stone, false)
	kit.cone(at + Vector3.UP * 2.6, 0.55, 2.3, stone)
	kit.sphere(at + Vector3.UP * 3.0, Vector3(0.7, 0.8, 0.5), stone)
	kit.sphere(at + Vector3.UP * 3.65, Vector3(0.4, 0.5, 0.42), stone)
	for side: float in [-1.0, 1.0]:
		var root := at + spin * Vector3(0.2 * side, 3.2, 0.2)
		for i in 4:
			var tip := at + spin * Vector3((1.5 - i * 0.22) * side, 4.6 - i * 0.65, 0.65)
			kit.beam(root, tip, 0.16, stone)


static func crate(kit: CityKit, at: Vector3, size: float) -> void:
	var wood := kit.flat("wood", Color(0.22, 0.13, 0.08), 0.8)
	var turn := Vector3(0, kit.rng.randf() * TAU, 0)
	kit.box(at + Vector3.UP * size * 0.5, Vector3.ONE * size, wood, true, turn)


static func barrel(kit: CityKit, at: Vector3) -> void:
	var rust := kit.flat("rust", Color(0.3, 0.12, 0.06), 0.75, 0.4)
	kit.cylinder(at + Vector3.UP * 0.5, 0.36, 1.0, rust)
