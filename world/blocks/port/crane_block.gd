class_name CraneBlock
extends PortBlock
## Портальный кран: по опорам можно взбежать, а под стрелой качается контейнер.

const HEIGHT := 19.0


func build(kit: CityKit, center: Vector3) -> void:
	var steel := PortProps.steel(kit)
	for x: float in [-9.0, 9.0]:
		for z: float in [-5.5, 5.5]:
			kit.box(center + Vector3(x, HEIGHT * 0.5, z), Vector3(1.2, HEIGHT, 1.2), steel)
		for i in 4:
			var low := i * HEIGHT / 4.0
			var high := (i + 1) * HEIGHT / 4.0
			var side := 1.0 if i % 2 else -1.0
			kit.beam(
				center + Vector3(x, low, -5.5 * side),
				center + Vector3(x, high, 5.5 * side),
				0.2,
				steel
			)
		kit.box(center + Vector3(x, HEIGHT, 0), Vector3(1.6, 1.4, 12.6), steel)
	for z: float in [-2.2, 2.2]:
		kit.box(center + Vector3(0, HEIGHT + 1.4, z), Vector3(34.0, 1.6, 1.0), steel)
	kit.box(center + Vector3(0, HEIGHT + 2.3, 0), Vector3(34.0, 0.2, 3.6), PortProps.planks(kit))
	kit.box(center + Vector3(-5.0, HEIGHT + 4.0, 0), Vector3(5.0, 3.4, 4.6), PortProps.rust(kit))
	kit.box(
		center + Vector3(-2.46, HEIGHT + 4.4, 0),
		Vector3(0.12, 1.4, 3.6),
		kit.glow("crane_cab", Color(1.0, 0.7, 0.3), 2.0),
		false
	)
	for side: float in [-1.0, 1.0]:
		var beacon := center + Vector3(16.8 * side, HEIGHT + 2.8, 0)
		kit.sphere(beacon, Vector3.ONE * 0.6, kit.glow("beacon", Color(1, 0.05, 0.05), 6.0))
	var hook := center + Vector3(4.0, 8.0, 0)
	kit.beam(
		hook + Vector3.UP * 2.8, center + Vector3(4.0, HEIGHT + 1.0, 0), 0.07, PortProps.rust(kit)
	)
	PortProps.container(kit, hook, 0.3)
	PortProps.container(kit, center + Vector3(-3.6, 0, 0), 0.1)
	PortProps.container(kit, center + Vector3(-3.4, 2.6, 0.4), PI * 0.5)
	PortProps.barrels(kit, center + Vector3(4.0, 0, 8.0), 7)
