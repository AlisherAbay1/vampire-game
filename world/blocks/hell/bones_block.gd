class_name BonesBlock
extends HellBlock
## Скелет древнего чудовища: под рёбрами можно пройти, по хребту пробежать.


func build(kit: CityKit, center: Vector3) -> void:
	var bone := HellProps.bone(kit)
	for i in 7:
		var z := -8.0 + i * 2.5
		var wide := 5.0 - absf(i - 2.5) * 0.45
		var spine := center + Vector3(0, 6.4 - absf(i - 3) * 0.25, z)
		kit.box(spine, Vector3(1.3, 0.9, 2.2), bone)
		kit.cone(spine + Vector3.UP * 1.0, 0.3, 1.4, bone)
		for side: float in [-1.0, 1.0]:
			var points: Array[Vector3] = [
				spine,
				spine + Vector3(wide * 0.75 * side, -0.4, 0),
				spine + Vector3(wide * side, -3.0, 0),
				Vector3(center.x + wide * 0.75 * side, 0, spine.z)
			]
			for k in 3:
				kit.beam(points[k], points[k + 1], 0.34 - k * 0.06, bone)
			kit.wall(points[2] + Vector3.DOWN * 1.5, Vector3(0.6, 3.4, 0.6))
	HellProps.skull(kit, center + Vector3(0, 0, 9.0), 4.2)
	kit.wall(center + Vector3(0, 1.8, 8.6), Vector3(3.6, 3.8, 3.6))
	_litter(kit, center, 4)
