class_name PortProps
## Предметы порта: контейнеры, сваи, якоря, сети и бочки.

const LAMP := Color(0.55, 1.0, 0.85)
const WATER := Color(0.03, 0.17, 0.2)
const PAINTS: Array[Color] = [
	Color(0.42, 0.11, 0.06),
	Color(0.05, 0.2, 0.3),
	Color(0.12, 0.27, 0.19),
	Color(0.45, 0.29, 0.06),
	Color(0.3, 0.31, 0.33)
]


static func planks(kit: CityKit) -> String:
	return kit.ground("pier", CityKit.Ground.PLANKS, Color(0.24, 0.19, 0.15))


static func wood(kit: CityKit) -> String:
	return kit.flat("wet_wood", Color(0.13, 0.1, 0.085), 0.45)


static func rust(kit: CityKit) -> String:
	return kit.flat("rust", Color(0.3, 0.12, 0.06), 0.75, 0.4)


static func steel(kit: CityKit) -> String:
	return kit.flat("crane_steel", Color(0.5, 0.33, 0.05), 0.5, 0.4)


static func concrete(kit: CityKit) -> String:
	return kit.flat("concrete", Color(0.24, 0.26, 0.27), 0.85)


## Морской контейнер, длинной стороной вдоль Z до поворота.
static func container(kit: CityKit, at: Vector3, turn: float) -> void:
	var index := kit.rng.randi() % PAINTS.size()
	var paint := kit.flat("container%d" % index, PAINTS[index], 0.6, 0.35)
	var dark := kit.flat("container_rib%d" % index, PAINTS[index].darkened(0.35), 0.7, 0.35)
	var spin := Basis.from_euler(Vector3(0, turn, 0))
	var angles := Vector3(0, turn, 0)
	kit.box(at + Vector3.UP * 1.3, Vector3(2.5, 2.6, 6.2), paint, true, angles)
	for side: float in [-1.0, 1.0]:
		for i in 9:
			var rib := at + spin * Vector3(1.27 * side, 1.3, -2.6 + i * 0.65)
			kit.box(rib, Vector3(0.07, 2.3, 0.26), dark, false, angles)
		var door := at + spin * Vector3(0.6 * side, 1.3, 3.13)
		kit.box(door, Vector3(1.1, 2.3, 0.05), dark, false, angles)
		for bar: float in [-0.25, 0.25]:
			var rod := door + spin * Vector3(bar, 0, 0.06)
			kit.box(rod, Vector3(0.06, 2.3, 0.05), concrete(kit), false, angles)


static func barrels(kit: CityKit, at: Vector3, count: int) -> void:
	for i in count:
		var turn := i * 2.4
		CityProps.barrel(kit, at + Vector3(cos(turn), 0, sin(turn)) * sqrt(i) * 0.75)


static func bollard(kit: CityKit, at: Vector3) -> void:
	var iron := kit.flat("iron", Color(0.05, 0.05, 0.06), 0.5, 0.6)
	kit.cylinder(at + Vector3.UP * 0.35, 0.25, 0.7, iron)
	kit.cylinder(at + Vector3.UP * 0.74, 0.38, 0.14, iron, false)


static func anchor(kit: CityKit, at: Vector3, size: float) -> void:
	var iron := rust(kit)
	kit.beam(at, at + Vector3.UP * 4.4 * size, 0.28 * size, iron)
	kit.beam(at + Vector3(-1.5, 3.7, 0) * size, at + Vector3(1.5, 3.7, 0) * size, 0.2 * size, iron)
	for side: float in [-1.0, 1.0]:
		var elbow := at + Vector3(1.4 * side, 0.7, 0) * size
		var tip := at + Vector3(2.2 * side, 2.0, 0) * size
		kit.beam(at + Vector3.UP * 0.1, elbow, 0.26 * size, iron)
		kit.beam(elbow, tip, 0.22 * size, iron)
		kit.cone(tip + Vector3.UP * 0.2 * size, 0.45 * size, 0.9 * size, iron)
	for i in 8:
		var turn := TAU * i / 8.0
		var here := Vector3(cos(turn), sin(turn), 0) * 0.55
		var next := Vector3(cos(turn + TAU / 8.0), sin(turn + TAU / 8.0), 0) * 0.55
		var eye := at + Vector3.UP * 4.9 * size
		kit.beam(eye + here * size, eye + next * size, 0.12 * size, iron)


## Уличный фонарь с холодным светом.
static func lamp(kit: CityKit, at: Vector3) -> void:
	kit.cylinder(at + Vector3.UP * 2.6, 0.09, 5.2, concrete(kit))
	kit.box(at + Vector3(0.6, 5.2, 0), Vector3(1.5, 0.12, 0.2), concrete(kit), false)
	kit.box(at + Vector3(1.1, 5.08, 0), Vector3(0.7, 0.12, 0.3), kit.glow("port_lamp", LAMP), false)
	kit.light(at + Vector3(1.1, 4.7, 0), LAMP, 3.2, 16.0)


## Настил на сваях над водой.
static func pier(kit: CityKit, at: Vector3, size: Vector2) -> void:
	kit.box(at + Vector3.DOWN * 0.05, Vector3(size.x, 0.3, size.y), planks(kit))
	var across := maxi(int(size.x / 4.0), 1)
	var along := maxi(int(size.y / 4.0), 1)
	for x in across + 1:
		for z in along + 1:
			var foot := Vector3(
				size.x * (float(x) / across - 0.5), 0, size.y * (float(z) / along - 0.5)
			)
			kit.cylinder(at + foot * 0.94 + Vector3.DOWN * 0.45, 0.22, 1.3, wood(kit), false)
