class_name ShipBlock
extends PortBlock
## Корабль-призрак на четыре квартала: по сходням можно взойти на палубу, по мачтам взбежать.

const HOLE := Vector2(52.0, 30.0)
const LENGTH := 40.0
const BEAM := 10.0
const DECK := 5.0


func span() -> Vector2i:
	return Vector2i(2, 2)


func open_points() -> Array[Vector3]:
	return [
		Vector3(-20, 0.1, 23),
		Vector3(0, 0.1, 23),
		Vector3(20, 0.1, 23),
		Vector3(-9, 0.1, -24),
		Vector3(9, 0.1, -24)
	]


func foundation(kit: CityKit, center: Vector3, street: String) -> void:
	Basin.dig(kit, center, Vector2(span()) * PITCH, HOLE, street, PortProps.concrete(kit))


func ground(_kit: CityKit, _center: Vector3) -> void:
	pass


func build(kit: CityKit, center: Vector3) -> void:
	_flood(kit, center, HOLE)
	_hull(kit, center)
	_masts(kit, center + Vector3.UP * DECK)
	_stern(kit, center + Vector3(-LENGTH * 0.38, DECK, 0))
	var wood := PortProps.wood(kit)
	for x: float in [-6.0, 10.0]:
		kit.ramp(center + Vector3(x, 0, 18.0), center + Vector3(x, DECK, 4.6), 2.6, wood)
	for x: float in [-24.0, -18.0, -12.0, -1.0, 4.0, 16.0, 22.0]:
		PortProps.bollard(kit, center + Vector3(x, 0, 16.6))
	for side: float in [-1.0, 1.0]:
		PortProps.container(kit, center + Vector3(24.0 * side, 0, 23.0), PI * 0.5)
		PortProps.container(kit, center + Vector3(22.0 * side, 0, -23.0), PI * 0.5 + 0.1)
		PortProps.barrels(kit, center + Vector3(14.0 * side, 0, 24.0), 7)
	PortProps.anchor(kit, center + Vector3(0, 0, -22.0), 1.1)


## Борта из досок сходятся к носу, в пробоинах мерцает зелёное.
func _hull(kit: CityKit, center: Vector3) -> void:
	var wood := PortProps.wood(kit)
	var trim := kit.flat("ship_trim", Color(0.26, 0.2, 0.1), 0.5)
	var ghost := kit.glow("ghost", Color(0.25, 1.0, 0.7), 2.4)
	var slices := 10
	for i in slices:
		var share := (i + 0.5) / slices
		var x := (share - 0.5) * LENGTH
		var wide := BEAM * minf(1.0, 0.25 + 2.4 * (1.0 - share)) * (0.86 if i == 0 else 1.0)
		var step := LENGTH / slices + 0.02
		kit.box(center + Vector3(x, 2.0, 0), Vector3(step, 5.8, wide * 0.94), wood)
		kit.box(center + Vector3(x, DECK - 0.1, 0), Vector3(step, 0.3, wide), PortProps.planks(kit))
		for side: float in [-1.0, 1.0]:
			if i in [3, 4, 6, 7] and side > 0.0:
				continue
			var rail := center + Vector3(x, DECK + 0.5, wide * 0.5 * side)
			kit.box(rail, Vector3(step, 1.1, 0.24), wood)
			kit.box(rail + Vector3.UP * 0.6, Vector3(step, 0.16, 0.4), trim, false)
		for side: float in [-1.0, 1.0]:
			var port := center + Vector3(x, 3.0, wide * 0.475 * side)
			kit.box(port, Vector3(1.0, 1.0, 0.2), ghost if i % 3 else trim, false)
	var bow := center + Vector3(LENGTH * 0.5, DECK, 0)
	kit.beam(bow + Vector3(-1.0, 0.4, 0), bow + Vector3(9.0, 4.0, 0), 0.3, wood)
	HellProps.skull(kit, bow + Vector3(0.6, -2.2, 0), 2.0, PI * 0.5)
	kit.light(center + Vector3(0, 2.0, 8.0), Color(0.25, 1.0, 0.7), 3.0, 18.0)


func _masts(kit: CityKit, deck: Vector3) -> void:
	var wood := PortProps.wood(kit)
	var cloth := kit.flat("torn_sail", Color(0.5, 0.55, 0.52), 1.0, 0.0, 0.05)
	for mast: Array in [[-8.0, 17.0], [3.0, 21.0], [12.5, 15.0]]:
		var foot := deck + Vector3(mast[0], 0, 0)
		var height: float = mast[1]
		kit.cylinder(foot + Vector3.UP * height * 0.5, 0.42, height, wood)
		for level in 2:
			var yard := foot + Vector3.UP * height * (0.5 + level * 0.36)
			var wide := 6.4 - level * 1.8
			kit.beam(yard + Vector3(0, 0, -wide), yard + Vector3(0, 0, wide), 0.2, wood)
			for i in 6:
				if kit.rng.randf() < 0.22:
					continue
				var drop := height * 0.3 * kit.rng.randf_range(0.6, 1.0)
				var strip := yard + Vector3(0.3, -drop * 0.5, wide * (i / 2.5 - 1.0) * 0.86)
				var lean := Vector3(0, 0, 0.12)
				kit.box(strip, Vector3(0.07, drop, wide * 0.36), cloth, false, lean)
		var nest := foot + Vector3.UP * height * 0.78
		kit.cylinder(nest, 1.3, 0.3, wood)
		for side: float in [-1.0, 1.0]:
			var stay := deck + Vector3(mast[0] - 3.0, 0.6, 4.8 * side)
			kit.beam(stay, nest, 0.05, wood)
	kit.sphere(
		deck + Vector3(3.0, 21.6, 0),
		Vector3.ONE * 0.8,
		kit.glow("ghost", Color(0.25, 1.0, 0.7), 2.4)
	)


## Кормовая надстройка с каютой капитана, штурвалом и источником.
func _stern(kit: CityKit, at: Vector3) -> void:
	var wood := PortProps.wood(kit)
	var ghost := kit.glow("ghost", Color(0.25, 1.0, 0.7), 2.4)
	kit.box(at + Vector3.UP * 1.7, Vector3(8.0, 3.4, BEAM * 0.86), wood)
	kit.box(at + Vector3.UP * 3.5, Vector3(8.6, 0.3, BEAM * 0.94), PortProps.planks(kit))
	kit.stairs(at + Vector3(7.6, 0, -2.6), at + Vector3(4.2, 3.65, -2.6), 2.0, wood)
	for i in 4:
		var window := at + Vector3(-4.05, 1.8, -3.0 + i * 2.0)
		kit.box(window, Vector3(0.12, 1.5, 1.2), ghost, false)
	var wheel := at + Vector3(2.4, 5.0, 1.4)
	kit.box(wheel + Vector3(0, -0.8, 0), Vector3(0.4, 1.2, 0.5), wood)
	for i in 8:
		var turn := TAU * i / 8.0
		var out := Vector3(0, sin(turn), cos(turn))
		kit.beam(wheel + Vector3(0.3, 0, 0), wheel + Vector3(0.3, 0, 0) + out * 1.0, 0.05, wood)
		var next := Vector3(0, sin(turn + TAU / 8.0), cos(turn + TAU / 8.0))
		kit.beam(
			wheel + Vector3(0.3, 0, 0) + out * 0.8,
			wheel + Vector3(0.3, 0, 0) + next * 0.8,
			0.07,
			wood
		)
	kit.cylinder(at + Vector3(-1.8, 3.8, 0), 1.7, 0.4, PortProps.concrete(kit), false)
	kit.attach(BloodSpring.create(at + Vector3(-1.8, 4.04, 0), 1.5))
