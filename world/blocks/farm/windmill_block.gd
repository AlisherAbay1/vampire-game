class_name WindmillBlock
extends FarmBlock
## Ветряная мельница: крылья крутятся, а по спирали вокруг башни можно взбежать на балкон.

const HALF := 4.2
const HEIGHT := 15.0


func build(kit: CityKit, center: Vector3) -> void:
	_lawn(kit, center)
	var wood := FarmProps.wood(kit)
	var wall := kit.masonry("mill_stone", Color(0.33, 0.29, 0.27))
	kit.box(center + Vector3.UP * HEIGHT * 0.5, Vector3(HALF * 2, HEIGHT, HALF * 2), wall)
	CityProps.spiral(kit, center, HALF, HEIGHT - 0.4, 4, 2.0, wood)
	var deck := center + Vector3.UP * HEIGHT
	kit.box(deck, Vector3(HALF * 2 + 3.6, 0.5, HALF * 2 + 3.6), wood)
	kit.box(deck + Vector3.UP * 2.8, Vector3(6.4, 5.2, 6.4), wall)
	kit.pyramid(deck + Vector3.UP * 7.4, 5.6, 4.6, kit.flat("shingle", Color(0.13, 0.1, 0.1), 0.95))
	var glow := kit.glow("mill_window", Color(1.0, 0.62, 0.25), 2.0)
	for turn in 4:
		var spin := Basis.from_euler(Vector3(0, PI * 0.5 * turn, 0))
		for level: float in [4.0, 10.0]:
			var window := center + spin * Vector3(0, level, HALF + 0.05)
			kit.box(window, Vector3(1.2, 1.8, 0.12), glow, false, Vector3(0, PI * 0.5 * turn, 0))
	_wings(kit, deck + Vector3(0, 3.4, 4.2))
	kit.beam(deck + Vector3(0, 3.4, 3.0), deck + Vector3(0, 3.4, 4.3), 0.4, wood)
	for i in 3:
		FarmProps.bale(kit, center + Vector3(-9.0 + i * 2.2, 0, 9.0), i * 0.8)
	_pumpkins(kit, center, 4)


func _wings(kit: CityKit, at: Vector3) -> void:
	var hub := Spinner.create(at, Vector3(0, 0, -0.55))
	var part := kit.moving(hub)
	var wood := FarmProps.wood(kit)
	var cloth := kit.flat("sail", Color(0.5, 0.44, 0.35), 1.0)
	part.sphere(Vector3.ZERO, Vector3.ONE * 1.4, wood)
	for i in 4:
		var turn := PI * 0.5 * i + 0.4
		var spin := Basis(Vector3.BACK, turn)
		var angles := Vector3(0, 0, turn)
		part.box(spin * Vector3(0, 5.6, 0), Vector3(0.3, 11.2, 0.2), wood, false, angles)
		part.box(spin * Vector3(0.95, 6.6, 0.05), Vector3(1.6, 8.4, 0.06), cloth, false, angles)
		for k in 6:
			var rung := spin * Vector3(0.95, 2.6 + k * 1.6, 0.12)
			part.box(rung, Vector3(1.9, 0.12, 0.1), wood, false, angles)
	part.finish()
