class_name BambooBlock
extends SnowBlock
## Бамбуковая роща с тропой из алых ворот.


func build(kit: CityKit, center: Vector3) -> void:
	var stem := kit.flat("bamboo", Color(0.18, 0.32, 0.14), 0.55)
	var leaves := kit.foliage("bamboo_leaves", Color(0.12, 0.26, 0.12))
	for i in 5:
		SnowProps.torii(kit, center + Vector3(0, 0, -9.0 + i * 4.5), 0.82)
	for x in 6:
		for z in 9:
			var side := -1.0 if x < 3 else 1.0
			var at := Vector3(side * (4.6 + (x % 3) * 2.6), 0, -9.6 + z * 2.4)
			at += Vector3(kit.rng.randf_range(-0.8, 0.8), 0, kit.rng.randf_range(-0.8, 0.8))
			if kit.rng.randf() < 0.2:
				continue
			var height := kit.rng.randf_range(8.0, 13.0)
			kit.cylinder(center + at + Vector3.UP * height * 0.5, 0.13, height, stem)
			for k in 2:
				var crown := center + at + Vector3.UP * (height * (0.72 + k * 0.25))
				kit.sphere(crown, Vector3(2.2 - k * 0.6, 1.9, 2.2 - k * 0.6), leaves)
	_drifts(kit, center, 4)
