class_name ForgeBlock
extends HellBlock
## Кузня душ: печи, наковальни и клетки на цепях.


func build(kit: CityKit, center: Vector3) -> void:
	var rock := HellProps.rock(kit)
	var iron := kit.flat("iron", Color(0.05, 0.05, 0.06), 0.5, 0.6)
	for side: float in [-1.0, 1.0]:
		var hall := center + Vector3(6.8 * side, 0, 0)
		kit.box(hall + Vector3.UP * 3.0, Vector3(7.0, 6.0, 15.0), HellProps.brick(kit))
		kit.gable(hall + Vector3.UP * 7.4, Vector3(8.0, 2.8, 15.8), rock)
		for i in 3:
			var mouth := hall + Vector3(-3.55 * side, 1.4, -5.0 + i * 5.0)
			kit.box(mouth, Vector3(0.1, 2.0, 2.4), HellProps.fire(kit), false)
			kit.cylinder(hall + Vector3(1.6 * side, 9.5, -5.0 + i * 5.0), 0.7, 5.0, rock)
	for i in 3:
		var post := center + Vector3(0, 0, -7.0 + i * 7.0)
		kit.beam(post + Vector3(-3.3, 6.2, 0), post + Vector3(3.3, 6.2, 0), 0.2, iron)
		HellProps.chain(kit, post + Vector3(0, 6.2, 0), post + Vector3(0.1, 3.9, 0))
		_cage(kit, post + Vector3.UP * 3.0, iron)
	kit.light(center + Vector3.UP * 2.0, HellProps.FIRE, 4.0, 16.0)
	kit.box(center + Vector3(0, 0.5, 3.5), Vector3(1.0, 1.0, 1.6), iron)


func _cage(kit: CityKit, at: Vector3, iron: String) -> void:
	for level: float in [-0.8, 0.8]:
		kit.cylinder(at + Vector3.UP * level, 0.65, 0.12, iron, false)
	for i in 8:
		var turn := TAU * i / 8.0
		var out := Vector3(cos(turn), 0, sin(turn)) * 0.6
		kit.beam(at + out + Vector3.DOWN * 0.8, at + out + Vector3.UP * 0.8, 0.04, iron)
	HellProps.skull(kit, at + Vector3.DOWN * 0.7, 0.5)
