class_name TempleBlock
extends DesertBlock
## Колонный зал: ряды колонн держат остатки крыши, по которой можно бежать.


func build(kit: CityKit, center: Vector3) -> void:
	_slabs(kit, center, 23.0)
	var stone := DesertProps.stone(kit)
	for x in 4:
		for z in 4:
			var at := center + Vector3(-8.4 + x * 5.6, 0, -8.4 + z * 5.6)
			var height := 9.0 if x in [1, 2] else 7.4
			if kit.rng.randf() < 0.16:
				DesertProps.column(kit, at, 0.95, height * 0.4)
				kit.beam(at + Vector3(1, 0.8, 1), at + Vector3(3.6, 0.8, 2.6), 0.8, stone)
			else:
				DesertProps.column(kit, at, 0.95, height)
	for x in 4:
		var height := 9.7 if x in [1, 2] else 8.1
		for z in 3:
			if kit.rng.randf() < 0.75:
				var at := Vector3(-8.4 + x * 5.6, height + 0.4, -5.6 + z * 5.6)
				kit.box(center + at, Vector3(4.6, 0.8, 5.5), stone)
	for side: float in [-1.0, 1.0]:
		DesertProps.jackal(kit, center + Vector3(2.8 * side, 0, 10.6), 0.0, 1.1)
	DesertProps.torch(kit, center, 3.0)
	_drift(kit, center, 3)
