class_name ResidentialBlock
extends CityBlock
## Жилой квартал: четыре дома и проходы между ними.


func build(kit: CityKit, center: Vector3) -> void:
	for x: float in [-1.0, 1.0]:
		for z: float in [-1.0, 1.0]:
			var at := center + Vector3(x, 0, z) * SIZE * 0.2375
			if kit.rng.randf() < 0.1:
				var paint := kit.flat("dumpster", Color(0.08, 0.2, 0.14), 0.7)
				kit.box(at + Vector3.UP * 0.6, Vector3(3.0, 1.2, 1.4), paint)
			else:
				_house(kit, at)


func _house(kit: CityKit, at: Vector3) -> void:
	var rng := kit.rng
	var size := Vector3(
		rng.randf_range(8.0, 9.4), rng.randf_range(9.0, 30.0), rng.randf_range(8.0, 9.4)
	)
	kit.box(at + Vector3.UP * size.y * 0.5, size, kit.random_facade())
	var roof := kit.flat("roof", Color(0.06, 0.055, 0.075), 0.9)
	kit.box(at + Vector3.UP * (size.y + 0.2), Vector3(size.x + 0.5, 0.4, size.z + 0.5), roof, false)
	if rng.randf() < 0.5:
		var tank := Vector3(rng.randf_range(1.5, 3.0), rng.randf_range(1.5, 3.0), 2.0)
		kit.box(at + Vector3(1.0, size.y + tank.y * 0.5, -1.0), tank, roof, false)
