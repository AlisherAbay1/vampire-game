class_name CrystalBlock
extends GroveBlock
## Кристаллы проросли сквозь скалу. По уступам можно взбежать на вершину к источнику.


func build(kit: CityKit, center: Vector3) -> void:
	var stone := kit.flat("grove_stone", Color(0.2, 0.22, 0.23), 0.9)
	var color := kit.rng.randi() % 2
	kit.mound(center, Vector3(15.0, 3.0, 15.0), GroveProps.moss(kit))
	for i in 7:
		var turn := i * 0.9 + 0.4
		var height := 2.4 + i * 1.05
		var at := center + Vector3(cos(turn), 0, sin(turn)) * (6.6 - i * 0.5)
		kit.box(
			at + Vector3.UP * height * 0.5,
			Vector3(3.4, height, 3.4),
			stone,
			true,
			Vector3(0, turn, 0)
		)
	kit.box(center + Vector3.UP * 4.9, Vector3(4.6, 9.8, 4.6), stone, true, Vector3(0, 0.4, 0))
	kit.attach(BloodSpring.create(center + Vector3.UP * 9.86, 1.8))
	for i in 15:
		var turn := i * 2.4
		var out := Vector3(cos(turn), 0, sin(turn))
		var away := 6.0 + (i % 4) * 1.4
		var height := kit.rng.randf_range(2.6, 7.4)
		GroveProps.crystal(
			kit, center + out * away, height, out * kit.rng.randf_range(0.1, 0.5), color
		)
	kit.light(center + Vector3(0, 4.0, 8.0), GroveProps.GLOWS[color], 4.5, 18.0)
	kit.light(center + Vector3(0, 4.0, -8.0), GroveProps.GLOWS[color], 4.5, 18.0)
