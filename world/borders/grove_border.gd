class_name GroveBorder
extends MapBorder
## Стена древних стволов и корней. Между ними кто-то смотрит.


func _segment(kit: CityKit, at: Vector3, out: Vector3) -> void:
	var rng := kit.rng
	var along := out.cross(Vector3.UP)
	var bark := GroveProps.bark(kit)
	for i in 3:
		var foot := (
			at + along * (i * 4.0 - 4.0 + rng.randf_range(-1, 1)) + out * rng.randf_range(3.0, 7.0)
		)
		var height := rng.randf_range(20.0, 34.0)
		var lean := along * rng.randf_range(-4, 4) + out * rng.randf_range(-2, 4)
		var girth := rng.randf_range(1.2, 2.3)
		kit.beam(foot, foot + Vector3.UP * height + lean, girth, bark)
		kit.beam(
			foot + Vector3.UP * 3.0,
			foot - out * 3.6 + along * rng.randf_range(-3, 3),
			girth * 0.4,
			bark
		)
		var crown := Vector3(
			rng.randf_range(13, 18), rng.randf_range(8, 11), rng.randf_range(13, 18)
		)
		kit.sphere(foot + Vector3.UP * height + lean, crown, GroveProps.leaves(kit, rng.randi()))
	if rng.randf() < 0.45:
		var eyes := (
			at + out * 2.2 + along * rng.randf_range(-4, 4) + Vector3.UP * rng.randf_range(2, 6)
		)
		var glow := GroveProps.shine(kit, 2, 4.0)
		for side: float in [-1.0, 1.0]:
			kit.sphere(eyes + along * 0.45 * side, Vector3(0.4, 0.55, 0.4), glow)
	GroveProps.ferns(kit, at + out * 1.2, 3.0, 5)
