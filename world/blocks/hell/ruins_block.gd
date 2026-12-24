class_name RuinsBlock
extends HellBlock
## Развалины храма: разбитые колонны и арки разной высоты.


func build(kit: CityKit, center: Vector3) -> void:
	var stone := kit.flat("ruin", Color(0.2, 0.13, 0.13), 0.95)
	kit.box(center + Vector3.UP * 0.12, Vector3(18, 0.24, 18), stone)
	for x: float in [-7.0, -2.4, 2.4, 7.0]:
		for z: float in [-7.0, 7.0]:
			var at := center + Vector3(x, 0.24, z)
			var height := kit.rng.randf_range(3.0, 9.0)
			kit.cylinder(at + Vector3.UP * height * 0.5, 0.8, height, stone)
			kit.box(at + Vector3.UP * 0.25, Vector3(2.0, 0.5, 2.0), stone)
			if height > 6.0:
				kit.box(at + Vector3.UP * height, Vector3(2.4, 0.6, 2.4), stone)
	for side: float in [-1.0, 1.0]:
		var wall := center + Vector3(8.4 * side, 0, 0)
		kit.box(wall + Vector3(0, 3.0, 1.8), Vector3(1.0, 6.0, 4.0), stone)
		kit.box(wall + Vector3(0, 1.4, -2.4), Vector3(1.0, 2.8, 3.4), stone)
	kit.box(center + Vector3.UP * 0.9, Vector3(3.4, 1.4, 2.0), stone)
	kit.sphere(center + Vector3.UP * 1.9, Vector3.ONE * 0.7, HellProps.fire(kit))
	kit.light(center + Vector3.UP * 3.0, Color(1.0, 0.15, 0.3), 3.0, 15.0)
	_litter(kit, center, 3)
