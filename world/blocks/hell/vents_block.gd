class_name VentsBlock
extends HellBlock
## Поле жерл: огонь бьёт из земли, ошпаривая толпу и подбрасывая вампира на соседние крыши.


func build(kit: CityKit, center: Vector3) -> void:
	var rock := HellProps.rock(kit)
	var accent := Color(1.0, 0.8, 0.25)
	var spots: Array[Vector3] = [Vector3(-6, 0, -5), Vector3(6.4, 0, -2), Vector3(-1.5, 0, 7)]
	for spot in spots:
		var at := center + spot
		for i in 12:
			var turn := TAU * i / 12.0
			var size := kit.rng.randf_range(0.8, 1.4)
			var stone := at + Vector3(cos(turn), 0, sin(turn)) * 2.7
			kit.sphere(stone + Vector3.UP * 0.05, Vector3(size, size * 0.7, size), rock)
		kit.cylinder(at + Vector3.UP * 0.06, 2.2, 0.05, _lava(kit), false)
		kit.attach(Geyser.create(at, Matter.Kind.FIRE, HellProps.FIRE, accent, 10.0))
	for i in 7:
		var turn := i * 2.4 + 0.8
		var at := center + Vector3(cos(turn), 0, sin(turn)) * kit.rng.randf_range(8.6, 10.4)
		HellProps.spire(kit, at, 1.0, kit.rng.randf_range(4.0, 9.0))
	kit.light(center + Vector3.UP * 2.5, HellProps.FIRE, 3.5, 18.0)


func _lava(kit: CityKit) -> String:
	return kit.ground("lava", CityKit.Ground.LAVA, Color(1.0, 0.25, 0.03))
