class_name FactoryBlock
extends IndustrialBlock
## Литейный завод: три трубы, купол и трубы вдоль стен.


func build(kit: CityKit, center: Vector3) -> void:
	var tin := kit.flat("tin", Color(0.16, 0.17, 0.19), 0.5, 0.6)
	var rust := kit.flat("rust", Color(0.3, 0.12, 0.06), 0.75, 0.4)
	kit.box(center + Vector3(-3, 7, -2), Vector3(14, 14, 15), kit.facade(CityKit.Facade.BRICK, 0))
	kit.box(center + Vector3(-3, 14.3, -2), Vector3(14.8, 0.8, 15.8), tin, false)
	for i in 3:
		_chimney(kit, center + Vector3(-8 + i * 5.0, 14, -6), 20.0 - i * 3.0)
	kit.cylinder(center + Vector3(8, 4, -5), 3.2, 8.0, rust)
	kit.sphere(center + Vector3(8, 8, -5), Vector3(6.4, 4, 6.4), rust)
	kit.beam(center + Vector3(8, 9.5, -5), center + Vector3(2, 12, -5), 0.6, tin)
	kit.beam(center + Vector3(8, 6, -2), center + Vector3(8, 6, 8), 0.45, tin)
	kit.beam(center + Vector3(8, 6, 8), center + Vector3(8, 0, 8), 0.45, tin)
	var furnace := center + Vector3(-3, 2, 5.55)
	kit.box(furnace, Vector3(4, 3.6, 0.15), kit.glow("furnace", Color(1.0, 0.35, 0.06), 3.5), false)
	kit.light(furnace + Vector3(0, 1, 2.5), Color(1.0, 0.4, 0.1), 4.0, 14.0)
