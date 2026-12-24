class_name PlazaBlock
extends CityBlock
## Центральная площадь с фонтаном крови и обелиском: здесь начинается игра.


func ground(kit: CityKit, center: Vector3) -> void:
	_pave(kit, center, kit.ground("plaza", CityKit.Ground.COBBLES, Color(0.24, 0.21, 0.27)))


func build(kit: CityKit, center: Vector3) -> void:
	var stone := kit.flat("stone", Color(0.3, 0.28, 0.33))
	var blood := kit.flat("blood", Color(0.35, 0.0, 0.02), 0.05)
	var gem := kit.glow("blood_gem", Color(1.0, 0.05, 0.12))
	var middle := center + Vector3(0, 0, -5)
	kit.cylinder(middle + Vector3.UP * 0.35, 3.4, 0.7, stone)
	kit.cylinder(middle + Vector3.UP * 0.71, 3.0, 0.04, blood, false)
	kit.box(middle + Vector3.UP * 1.0, Vector3(2.0, 1.4, 2.0), stone, false)
	kit.box(middle + Vector3.UP * 4.0, Vector3(1.1, 5.0, 1.1), stone)
	kit.pyramid(middle + Vector3.UP * 7.1, 0.78, 1.2, stone)
	kit.sphere(middle + Vector3.UP * 8.3, Vector3.ONE * 1.1, gem)
	kit.light(middle + Vector3.UP * 7.5, Color(1.0, 0.1, 0.15), 3.0, 16.0)
	for i in 4:
		var turn := TAU * (i + 0.5) / 4.0
		var out := Vector3(cos(turn), 0, sin(turn))
		kit.sphere(middle + out * 1.3 + Vector3.UP * 1.6, Vector3.ONE * 0.5, gem)
	for x: float in [-1.0, 1.0]:
		CityProps.statue(kit, center + Vector3(9.0 * x, 0, -8.5), PI * 0.5 * x)
		CityProps.statue(kit, center + Vector3(9.0 * x, 0, 8.5), PI * 0.5 * x)
		CityProps.bench(kit, center + Vector3(9.5 * x, 0, 1.5), -PI * 0.5 * x)
		CityProps.lamp(kit, center + Vector3(6.5 * x, 0, -9.5), Color(1.0, 0.45, 0.3))
