class_name BoatyardBlock
extends PortBlock
## Верфь: недостроенный остов на стапеле, лодки на козлах и ящики с рыбой.


func build(kit: CityKit, center: Vector3) -> void:
	var wood := PortProps.wood(kit)
	var fresh := kit.flat("fresh_wood", Color(0.36, 0.25, 0.14), 0.85)
	kit.beam(center + Vector3(-9.0, 1.4, -3.0), center + Vector3(9.0, 1.4, -3.0), 0.34, fresh)
	for i in 10:
		var x := -8.2 + i * 1.8
		var wide := 3.2 * sin(PI * (i + 1.0) / 11.0) + 0.6
		for side: float in [-1.0, 1.0]:
			var root := center + Vector3(x, 1.4, -3.0)
			var bend := root + Vector3(0, 1.3, wide * 0.8 * side)
			kit.beam(root, bend, 0.15, fresh)
			kit.beam(bend, bend + Vector3(0, 2.4, wide * 0.25 * side), 0.13, fresh)
			if i > 0 and i < 6:
				var plank := bend + Vector3(-0.9, 0.4, 0.1 * side)
				kit.box(plank, Vector3(1.9, 0.7, 0.12), wood, false)
		kit.box(center + Vector3(x, 0.6, -3.0), Vector3(0.4, 1.2, 1.2), PortProps.concrete(kit))
	for i in 3:
		var at := center + Vector3(-7.0 + i * 7.0, 0, 6.8)
		kit.box(at + Vector3(-1.2, 0.35, 0), Vector3(0.3, 0.7, 1.8), wood, false)
		kit.box(at + Vector3(1.2, 0.35, 0), Vector3(0.3, 0.7, 1.8), wood, false)
		CityProps.boat(kit, at + Vector3.UP * 0.7, 0.0, [wood, fresh][i % 2], 4.6, true)
	for i in 6:
		var crate := center + Vector3(-10.0 + (i % 2) * 1.1, (i / 2) * 0.62, 2.0)
		kit.box(crate + Vector3.UP * 0.3, Vector3(1.0, 0.6, 1.4), fresh)
	var silver := kit.flat("fish", Color(0.5, 0.56, 0.6), 0.2, 0.7)
	for i in 9:
		var fish := center + Vector3(-10.2 + kit.rng.randf() * 1.6, 1.95, 1.5 + kit.rng.randf())
		kit.sphere(fish, Vector3(0.16, 0.12, 0.6), silver, Vector3(0, kit.rng.randf() * TAU, 0))
