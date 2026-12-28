class_name SoulCart
extends Express
## Поезд вагонеток с душами: визжит на рельсах из костей и горит изнутри.


func _init() -> void:
	size = Vector3(3.0, 3.6, 16.0)
	horn = &"cart"
	color = Color(1.0, 0.3, 0.1)
	speed = 28.0


func _lay_track(kit: CityKit, line: float, half: float) -> void:
	var iron := kit.flat("iron", Color(0.05, 0.05, 0.06), 0.5, 0.6)
	for side: float in [-0.9, 0.9]:
		kit.box(Vector3(line + side, 0.08, 0), Vector3(0.14, 0.12, half * 2.0), iron, false)
	for i in int(half / 1.1):
		var tie := Vector3(line, 0.03, -half + i * 2.2)
		kit.box(tie, Vector3(2.8, 0.06, 0.3), HellProps.bone(kit), false)


func _dress(kit: CityKit) -> void:
	var iron := kit.flat("cart_iron", Color(0.13, 0.1, 0.1), 0.45, 0.7)
	for car in 3:
		var at := Vector3(0, 0, 5.4 - car * 5.4)
		kit.box(at + Vector3.UP * 1.3, Vector3(2.6, 1.6, 4.4), iron, false)
		kit.box(at + Vector3.UP * 2.15, Vector3(2.3, 0.16, 4.1), HellProps.fire(kit), false)
		for i in 5:
			var spot := Vector3(kit.rng.randf_range(-0.8, 0.8), 1.9, -1.7 + i * 0.85)
			HellProps.skull(kit, at + spot, kit.rng.randf_range(0.6, 0.9), kit.rng.randf() * TAU)
		for side: float in [-0.9, 0.9]:
			for wheel: float in [-1.4, 1.4]:
				kit.disc(at + Vector3(side, 0.45, wheel), 0.45, 0.2, iron)
	HellProps.skull(kit, Vector3(0, 0.8, 8.0), 2.4)
	kit.light(Vector3(0, 2.4, 8.5), HellProps.FIRE, 7.0, 18.0)
	kit.light(Vector3(0, 3.0, -3.0), HellProps.FIRE, 4.0, 12.0)
