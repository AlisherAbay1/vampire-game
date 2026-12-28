class_name QuayBlock
extends PortBlock
## Набережная с якорем погибших моряков и источником крови. Здесь начинается игра.


func build(kit: CityKit, center: Vector3) -> void:
	var stone := PortProps.concrete(kit)
	var middle := center + Vector3(0, 0, -5.4)
	kit.cylinder(middle + Vector3.UP * 0.3, 3.9, 0.6, stone)
	kit.attach(BloodSpring.create(middle + Vector3.UP * 0.64, 3.4))
	kit.cylinder(middle + Vector3.UP * 0.9, 0.9, 1.4, stone)
	PortProps.anchor(kit, middle + Vector3.UP * 1.4, 1.5)
	for side: float in [-1.0, 1.0]:
		for i in 4:
			PortProps.bollard(kit, center + Vector3(10.4 * side, 0, -9.0 + i * 6.0))
		CityProps.bench(kit, center + Vector3(8.0 * side, 0, 2.6), -PI * 0.5 * side)
		PortProps.barrels(kit, center + Vector3(8.4 * side, 0, -8.6), 6)
		CityProps.crate(kit, center + Vector3(7.0 * side, 0, 8.6), 1.4)
	for i in 3:
		var boat := center + Vector3(-7.0 + i * 7.0, 0.05, 10.0)
		if i != 1:
			CityProps.boat(kit, boat, 0.2 * i, PortProps.wood(kit), 4.0, true)
