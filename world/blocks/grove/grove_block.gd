class_name GroveBlock
extends CityBlock
## Общее для леса: мох вместо мостовой, грибы вместо фонарей, папоротник у обочин.


func ground(kit: CityKit, center: Vector3) -> void:
	kit.box(
		center + Vector3.UP * 0.02, Vector3(area().x, 0.04, area().y), GroveProps.moss(kit), false
	)
	for side: float in [-1.0, 1.0]:
		var edge := Vector3(area().x * 0.5 - 1.0, 0, 0) * side
		GroveProps.ferns(kit, center + edge, 1.4, 5)
		GroveProps.ferns(kit, center + Vector3(0, 0, area().y * 0.5 - 1.0) * side, 1.4, 5)


func lamp(kit: CityKit, at: Vector3) -> void:
	var color := kit.rng.randi() % 3
	GroveProps.buttons(kit, at, 7, color)
	kit.light(at + Vector3.UP * 1.4, GroveProps.GLOWS[color], 2.4, 11.0)
