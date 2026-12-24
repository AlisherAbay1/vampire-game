class_name CitadelBlock
extends HellBlock
## Цитадель повелителя: ступенчатая пирамида с троном и огненным оком.


func build(kit: CityKit, center: Vector3) -> void:
	var rock := HellProps.rock(kit)
	var brick := HellProps.brick(kit)
	var level := 0.0
	for i in 5:
		var wide := 19.0 - i * 3.4
		kit.box(center + Vector3.UP * (level + 2.4), Vector3(wide, 4.8, wide), brick)
		kit.box(center + Vector3.UP * (level + 4.7), Vector3(wide + 0.7, 0.5, wide + 0.7), rock)
		for normal: Vector3 in [Vector3.RIGHT, Vector3.LEFT, Vector3.FORWARD, Vector3.BACK]:
			var face := center + Vector3.UP * (level + 2.5) + normal * wide * 0.5
			HellProps.slits(kit, face, normal, wide - 1.5, 1.8)
		for x: float in [-1.0, 1.0]:
			for z: float in [-1.0, 1.0]:
				var corner := Vector3(x * wide * 0.5, level + 6.4, z * wide * 0.5)
				kit.cone(center + corner, 0.6, 3.6, rock)
		level += 4.9
	for side: float in [-1.0, 1.0]:
		for i in 5:
			var from := center + Vector3(side * (2.0 + i * 0.5), level + i * 2.4, 0)
			var to := (
				center
				+ Vector3(side * (2.6 + (0.5 if i < 3 else -0.7) * i), level + (i + 1) * 2.4, 0)
			)
			kit.beam(from, to, 0.7 - i * 0.11, rock)
	kit.sphere(center + Vector3.UP * (level + 6.0), Vector3(3.0, 4.2, 3.0), HellProps.fire(kit))
	kit.light(center + Vector3.UP * (level + 6.0), HellProps.FIRE, 8.0, 40.0)
	var gate := center + Vector3(0, 0, 9.6)
	kit.box(gate + Vector3.UP * 1.9, Vector3(3.2, 3.8, 0.2), HellProps.fire(kit), false)
	for side: float in [-1.0, 1.0]:
		HellProps.brazier(kit, gate + Vector3(3.4 * side, 0, 1.2), 2.8)
