class_name ThicketBlock
extends GroveBlock
## Чаща: кривые стволы, корни над тропой и чьи-то глаза в дуплах.


func build(kit: CityKit, center: Vector3) -> void:
	for x in 3:
		for z in 3:
			if kit.rng.randf() < 0.2:
				continue
			var spot := Vector3(-7.6 + x * 7.6, 0, -7.6 + z * 7.6)
			spot += Vector3(kit.rng.randf_range(-1.6, 1.6), 0, kit.rng.randf_range(-1.6, 1.6))
			var height := kit.rng.randf_range(10.0, 17.0)
			GroveProps.tree(kit, center + spot, height)
			if (x + z) % 2:
				_eyes(kit, center + spot, height * 0.055, kit.rng.randf() * TAU)
	GroveProps.ferns(kit, center, 10.5, 30)
	GroveProps.buttons(kit, center + Vector3(3.6, 0, 3.6), 8, kit.rng.randi())


func _eyes(kit: CityKit, at: Vector3, girth: float, turn: float) -> void:
	var spin := Basis.from_euler(Vector3(0, turn, 0))
	for side: float in [-1.0, 1.0]:
		var eye := at + spin * Vector3(0.2 * side, 2.2, girth + 0.12)
		kit.sphere(eye, Vector3(0.2, 0.28, 0.12), GroveProps.shine(kit, 2), Vector3(0, turn, 0))
