class_name MushroomBlock
extends GroveBlock
## Поляна грибов-великанов: с шляпки на шляпку можно упрыгать выше деревьев.


func build(kit: CityKit, center: Vector3) -> void:
	var color := kit.rng.randi() % 3
	var turn := kit.rng.randf() * TAU
	for grown: Array in [[0.0, 10.0, 5.2], [2.2, 6.6, 3.8], [3.9, 4.2, 3.0], [5.1, 2.4, 2.3]]:
		var angle: float = turn + grown[0]
		var away := 2.4 if grown[0] == 0.0 else 7.6
		var at := center + Vector3(cos(angle), 0, sin(angle)) * away
		GroveProps.mushroom(kit, at, grown[1], grown[2], color)
		color += 1
	for i in 5:
		var spot := Vector3(kit.rng.randf_range(-10, 10), 0, kit.rng.randf_range(-10, 10))
		GroveProps.buttons(kit, center + spot, 6, i)
	GroveProps.ferns(kit, center, 10.0, 16)
