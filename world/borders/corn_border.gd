class_name CornBorder
extends MapBorder
## Стена исполинской кукурузы, за ней чёрный лес и холмы.


func _segment(kit: CityKit, at: Vector3, out: Vector3) -> void:
	var rng := kit.rng
	var along := out.cross(Vector3.UP)
	var leaves := kit.sway("corn_leaves", FarmProps.CORN, Color(0.5, 0.4, 0.12))
	for i in 7:
		for row in 2:
			var spot := at + out * (1.4 + row * 1.6) + along * (i * 1.75 - 5.6 + row * 0.8)
			var height := rng.randf_range(6.0, 9.0)
			kit.stalk(spot, height, leaves)
	var hill := kit.flat("far_hill", Color(0.06, 0.07, 0.09), 1.0)
	kit.mound(at + out * 26.0, Vector3(40, rng.randf_range(9.0, 19.0), 34), hill)
	var crown := kit.foliage("night_tree", Color(0.07, 0.09, 0.06))
	for i in 2:
		var tree := at + out * rng.randf_range(8.0, 14.0) + along * rng.randf_range(-6, 6)
		var height := rng.randf_range(9.0, 15.0)
		kit.cylinder(tree + Vector3.UP * height * 0.3, 0.4, height * 0.6, hill, false)
		kit.sphere(tree + Vector3.UP * height * 0.8, Vector3(8, 8, 8), crown)
