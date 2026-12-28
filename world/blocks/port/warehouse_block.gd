class_name WarehouseBlock
extends PortBlock
## Кирпичные склады с пилообразной крышей и рампами. Проход насквозь открыт.


func build(kit: CityKit, center: Vector3) -> void:
	var brick := kit.random_facade(CityKit.Facade.BRICK)
	var tin := kit.flat("roof_tin", Color(0.16, 0.19, 0.2), 0.45, 0.5)
	for side: float in [-1.0, 1.0]:
		var at := center + Vector3(6.6 * side, 0, 0)
		kit.box(at + Vector3.UP * 4.0, Vector3(9.4, 8.0, 21.0), brick)
		for i in 4:
			var ridge := at + Vector3(0, 9.0, -7.9 + i * 5.25)
			kit.gable(ridge, Vector3(5.2, 2.0, 9.6), tin, Vector3(0, PI * 0.5, 0))
		for i in 3:
			var gate := at + Vector3(-4.75 * side, 1.6, -6.6 + i * 6.6)
			kit.box(gate, Vector3(0.12, 3.2, 3.4), PortProps.rust(kit), false)
			kit.box(
				gate + Vector3.UP * 2.1,
				Vector3(0.3, 0.5, 0.5),
				kit.glow("port_lamp", PortProps.LAMP),
				false
			)
			kit.box(
				gate + Vector3(-0.7 * side, -1.2, 0),
				Vector3(1.4, 0.8, 3.4),
				PortProps.concrete(kit)
			)
		kit.light(at + Vector3(-5.6 * side, 3.4, 0), PortProps.LAMP, 2.4, 12.0)
	for z: float in [-7.0, 7.0]:
		kit.box(center + Vector3(0, 7.0, z), Vector3(4.0, 0.4, 2.0), tin)
	CityProps.crate(kit, center + Vector3(0.5, 0, -3.0), 1.5)
	CityProps.crate(kit, center + Vector3(-0.4, 1.5, -3.1), 1.0)
	PortProps.barrels(kit, center + Vector3(-0.6, 0, 9.6), 4)
