class_name FairBlock
extends FarmBlock
## Брошенная ярмарка на четыре квартала: колесо обозрения и карусель крутятся сами.

const WHEEL := 14.0
const CABINS := 12


func span() -> Vector2i:
	return Vector2i(2, 2)


func open_points() -> Array[Vector3]:
	return [
		Vector3(0, 0.1, 4),
		Vector3(-14, 0.1, 2),
		Vector3(16, 0.1, 6),
		Vector3(0, 0.1, 24),
		Vector3(-24, 0.1, -24),
		Vector3(24, 0.1, 26)
	]


func build(kit: CityKit, center: Vector3) -> void:
	_lawn(kit, center)
	_wheel(kit, center + Vector3(0, 0, -16.0))
	_carousel(kit, center + Vector3(-15.0, 0, 13.0))
	for spot: Array in [
		[Vector3(-23, 0, -8), 5.0],
		[Vector3(23, 0, -8), 5.0],
		[Vector3(16, 0, 18), 6.5],
		[Vector3(24, 0, 6), 4.0]
	]:
		_tent(kit, center + spot[0], spot[1])
	var poles: Array[Vector3] = [
		Vector3(-8, 7, -2),
		Vector3(8, 7, -2),
		Vector3(9, 7, 12),
		Vector3(-5, 7, 24),
		Vector3(10, 7, 26)
	]
	for i in poles.size():
		var pole := center + poles[i]
		kit.box(pole - Vector3.UP * 3.5, Vector3(0.24, 7.0, 0.24), FarmProps.wood(kit))
		FarmProps.garland(kit, pole, center + poles[(i + 1) % poles.size()])
	kit.light(center + Vector3(0, 6, 8), Color(1.0, 0.7, 0.35), 4.0, 22.0)
	for i in 5:
		FarmProps.bale(kit, center + Vector3(-3.0 + i * 1.8, 0, 28.0), 0.0)


func _wheel(kit: CityKit, at: Vector3) -> void:
	var steel := FarmProps.red(kit)
	var bulb := kit.glow("wheel_bulb", Color(1.0, 0.72, 0.25), 4.0)
	var axle := at + Vector3.UP * (WHEEL + 2.6)
	for side: float in [-1.0, 1.0]:
		for foot: float in [-1.0, 1.0]:
			kit.beam(
				at + Vector3(7.0 * foot, 0, 2.4 * side),
				axle + Vector3(0, 0, 1.9 * side),
				0.35,
				steel
			)
			kit.wall(at + Vector3(6.6 * foot, 1.5, 2.4 * side), Vector3(1.0, 3.0, 1.0))
	kit.beam(axle + Vector3(0, 0, -2.2), axle + Vector3(0, 0, 2.2), 0.5, steel)
	var wheel := Spinner.create(axle, Vector3(0, 0, 0.14))
	var part := kit.moving(wheel)
	for i in CABINS:
		var here := TAU * i / CABINS
		var next := TAU * (i + 1) / CABINS
		var rim := Vector3(cos(here), sin(here), 0) * WHEEL
		var far := Vector3(cos(next), sin(next), 0) * WHEEL
		for side: float in [-1.3, 1.3]:
			var shift := Vector3(0, 0, side)
			part.beam(shift, rim + shift, 0.12, steel)
			part.beam(rim + shift, far + shift, 0.16, steel)
			for k in 4:
				part.sphere(rim.lerp(far, k / 4.0) + shift * 1.12, Vector3.ONE * 0.32, bulb)
		part.beam(rim + Vector3(0, 0, -1.3), rim + Vector3(0, 0, 1.3), 0.1, steel)
	part.finish()
	for i in CABINS:
		var turn := TAU * i / CABINS
		wheel.hang(_cabin(kit, i), Vector3(cos(turn), sin(turn), 0) * WHEEL)


func _cabin(kit: CityKit, index: int) -> Node3D:
	var colors: Array[Color] = [
		Color(0.5, 0.06, 0.05), Color(0.06, 0.22, 0.36), Color(0.5, 0.36, 0.06)
	]
	var cabin := Node3D.new()
	var part := kit.moving(cabin)
	var paint := part.flat("cabin%d" % (index % 3), colors[index % 3], 0.5)
	part.box(Vector3(0, -2.0, 0), Vector3(1.7, 1.0, 1.9), paint, false)
	part.box(Vector3(0, -0.5, 0), Vector3(1.9, 0.14, 2.1), paint, false)
	for x: float in [-0.75, 0.75]:
		for z: float in [-0.85, 0.85]:
			part.box(Vector3(x, -1.1, z), Vector3(0.08, 1.2, 0.08), paint, false)
	part.finish()
	return cabin


func _carousel(kit: CityKit, at: Vector3) -> void:
	var gold := kit.flat("gold", Color(0.75, 0.52, 0.18), 0.35, 0.8)
	kit.cylinder(at + Vector3.UP * 0.25, 7.4, 0.5, FarmProps.wood(kit))
	kit.cylinder(at + Vector3.UP * 3.0, 1.0, 5.6, gold)
	var ride := Spinner.create(at, Vector3(0, 0.5, 0))
	var part := kit.moving(ride)
	var red := FarmProps.red(kit)
	var white := FarmProps.white(kit)
	for i in 16:
		var turn := TAU * i / 16.0
		var out := Vector3(cos(turn), 0, sin(turn))
		var angles := Basis.looking_at(out * 6.8 + Vector3.DOWN * 2.6).get_euler()
		var panel := Vector3(2.7, 0.14, 7.6)
		part.box(out * 3.6 + Vector3.UP * 7.2, panel, red if i % 2 else white, false, angles)
		part.sphere(
			out * 7.2 + Vector3.UP * 5.7, Vector3.ONE * 0.36, kit.glow("wheel_bulb", Color.WHITE)
		)
		if i % 2 == 0:
			_horse(part, out * 5.4, -turn, i)
	part.finish()


## Лошадка на столбике, у каждой второй горят глаза.
func _horse(kit: CityKit, at: Vector3, turn: float, index: int) -> void:
	var gold := kit.flat("gold", Color(0.75, 0.52, 0.18), 0.35, 0.8)
	var hide := kit.flat("horse", Color(0.5, 0.48, 0.46), 0.5)
	var spin := Basis.from_euler(Vector3(0, turn, 0))
	var height := 1.5 + (index % 4) * 0.2
	kit.cylinder(at + Vector3.UP * 3.2, 0.06, 5.4, gold, false)
	kit.box(at + Vector3.UP * height, Vector3(0.55, 0.6, 1.7), hide, false, Vector3(0, turn, 0))
	kit.beam(
		at + spin * Vector3(0, height + 0.1, 0.7),
		at + spin * Vector3(0, height + 1.0, 1.2),
		0.2,
		hide
	)
	kit.beam(
		at + spin * Vector3(0, height + 1.0, 1.1),
		at + spin * Vector3(0, height + 0.7, 1.7),
		0.15,
		hide
	)
	for x: float in [-0.2, 0.2]:
		var eye := kit.glow("scare_eye", Color(1.0, 0.25, 0.05), 5.0)
		kit.sphere(at + spin * Vector3(x * 0.8, height + 1.05, 1.32), Vector3.ONE * 0.11, eye)
		for z: float in [-0.65, 0.6]:
			kit.beam(
				at + spin * Vector3(x, height - 0.2, z),
				at + spin * Vector3(x, height - 0.95, z + 0.25),
				0.08,
				hide
			)


## Полосатый шатёр с открытым входом.
func _tent(kit: CityKit, at: Vector3, radius: float) -> void:
	var red := FarmProps.red(kit)
	var white := FarmProps.white(kit)
	for i in 16:
		var turn := TAU * i / 16.0
		var out := Vector3(cos(turn), 0, sin(turn))
		var stripe := red if i % 2 else white
		var wide := TAU * radius / 16.0 + 0.1
		if i not in [3, 4, 5]:
			var angles := Vector3(0, -turn, 0)
			kit.box(
				at + out * radius + Vector3.UP * 1.7, Vector3(0.16, 3.4, wide), stripe, true, angles
			)
		var way := Basis.looking_at(out * radius + Vector3.DOWN * radius * 0.7).get_euler()
		var slope := radius * 1.3
		var middle := at + out * radius * 0.52 + Vector3.UP * (3.3 + radius * 0.36)
		kit.box(middle, Vector3(wide * 0.78, 0.12, slope), stripe, false, way)
	kit.wall(
		at + Vector3.UP * (3.5 + radius * 0.2), Vector3(radius * 1.4, radius * 0.4, radius * 1.4)
	)
	kit.box(
		at + Vector3.UP * (3.6 + radius * 0.9), Vector3(0.14, 2.4, 0.14), FarmProps.wood(kit), false
	)
	kit.light(at + Vector3.UP * 2.4, Color(1.0, 0.55, 0.25), 3.0, radius * 2.4)
