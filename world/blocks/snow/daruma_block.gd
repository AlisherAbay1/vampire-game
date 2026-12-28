class_name DarumaBlock
extends SnowBlock
## Двор великанов-дарум: круглые красные истуканы следят за улицей, у одного нет глаза.


func build(kit: CityKit, center: Vector3) -> void:
	_daruma(kit, center + Vector3(0, 0, -4.0), 8.0, true)
	for side: float in [-1.0, 1.0]:
		_daruma(kit, center + Vector3(8.0 * side, 0, -1.0), 4.2, side < 0.0)
		_daruma(kit, center + Vector3(5.2 * side, 0, 5.0), 2.2, true)
		SnowProps.stone_lantern(kit, center + Vector3(2.8 * side, 0, 8.6))
		SnowProps.pine(kit, center + Vector3(10.0 * side, 0, 8.6), 6.5)
	_drifts(kit, center, 6)


func _daruma(kit: CityKit, at: Vector3, size: float, has_both_eyes: bool) -> void:
	var red := kit.flat("daruma", Color(0.55, 0.04, 0.04), 0.4)
	var skin := kit.flat("daruma_face", Color(0.72, 0.62, 0.5), 0.7)
	var ink := kit.flat("ink", Color(0.02, 0.02, 0.025), 0.6)
	var gold := kit.flat("gold", Color(0.75, 0.52, 0.18), 0.35, 0.8)
	var middle := at + Vector3.UP * size * 0.46
	kit.sphere(middle, Vector3(1.0, 1.02, 0.96) * size, red)
	kit.wall(middle, Vector3(0.74, 0.84, 0.72) * size)
	kit.sphere(middle + Vector3(0, 0.12, 0.2) * size, Vector3(0.74, 0.56, 0.6) * size, skin)
	kit.sphere(
		middle + Vector3(0, 0.47, 0) * size, Vector3(0.7, 0.16, 0.7) * size, SnowProps.snow(kit)
	)
	for side: float in [-1.0, 1.0]:
		var eye := middle + Vector3(0.17 * side, 0.15, 0.462) * size
		kit.sphere(
			eye, Vector3(0.2, 0.2, 0.12) * size, kit.flat("eye_white", Color(0.8, 0.8, 0.78))
		)
		if has_both_eyes or side < 0.0:
			var pupil := kit.glow("daruma_eye", Color(1.0, 0.25, 0.05), 2.5)
			kit.sphere(eye + Vector3(0, 0, 0.055) * size, Vector3.ONE * 0.075 * size, pupil)
		var brow := middle + Vector3(0.18 * side, 0.29, 0.44) * size
		kit.box(brow, Vector3(0.24, 0.05, 0.08) * size, ink, false, Vector3(0, 0, -0.35 * side))
		var beard := middle + Vector3(0.2 * side, -0.02, 0.46) * size
		kit.box(beard, Vector3(0.2, 0.045, 0.07) * size, ink, false, Vector3(0, 0, 0.5 * side))
		for i in 3:
			var stripe := middle + Vector3(0.14 * side * (i + 0.6), -0.24, 0.42 - i * 0.05) * size
			kit.box(stripe, Vector3(0.03, 0.24, 0.05) * size, gold, false, Vector3(0.45, 0, 0))
