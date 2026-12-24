class_name PlazaBlock
extends CityBlock
## Центральная площадь с обелиском: здесь начинается игра.


func build(kit: CityKit, center: Vector3) -> void:
	var stone := kit.flat("stone", Color(0.3, 0.28, 0.33))
	var top := center + Vector3(0, 7.5, -5)
	kit.box(center + Vector3(0, 0.4, -5), Vector3(4, 0.8, 4), stone)
	kit.box(center + Vector3(0, 3.8, -5), Vector3(1.2, 6, 1.2), stone)
	kit.sphere(top, Vector3.ONE * 1.4, kit.glow("blood_gem", Color(1.0, 0.05, 0.12)))
	kit.light(top, Color(1.0, 0.1, 0.15), 3.0, 16.0)
	for side: float in [-1.0, 1.0]:
		kit.box(center + Vector3(8 * side, 0.3, 2), Vector3(0.8, 0.6, 4), stone)
