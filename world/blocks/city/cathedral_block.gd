class_name CathedralBlock
extends GothicBlock
## Собор с двумя шпилями, контрфорсами и окном-розой.


func build(kit: CityKit, center: Vector3) -> void:
	var wall := kit.facade(CityKit.Facade.GOTHIC, 0)
	var stone := kit.flat("stone", Color(0.3, 0.28, 0.33))
	var tiles := kit.flat("tiles0", Color(0.13, 0.07, 0.09), 0.85)
	kit.box(center + Vector3(0, 8, -1), Vector3(9, 16, 18), wall)
	kit.gable(center + Vector3(0, 19.5, -1), Vector3(10, 7, 18.6), tiles)
	kit.box(center + Vector3(0, 4.5, -3), Vector3(16, 9, 8), wall)
	kit.gable(center + Vector3(0, 11, -3), Vector3(8.6, 4, 16.6), tiles, Vector3(0, PI * 0.5, 0))
	for x: float in [-1.0, 1.0]:
		var tower := center + Vector3(5.2 * x, 0, 8)
		kit.box(tower + Vector3.UP * 12, Vector3(5, 24, 5), wall)
		kit.box(tower + Vector3.UP * 24, Vector3(5.8, 0.8, 5.8), stone, false)
		kit.pyramid(tower + Vector3.UP * 32, 3.9, 15.5, tiles)
		kit.box(tower + Vector3.UP * 41, Vector3(0.2, 3.0, 0.2), stone, false)
		kit.box(tower + Vector3.UP * 41.4, Vector3(1.4, 0.2, 0.2), stone, false)
		for z: float in [-1.0, 1.0]:
			for corner: float in [-1.0, 1.0]:
				kit.cone(tower + Vector3(corner * 2.5, 26, z * 2.5), 0.5, 4.0, tiles)
		for i in 4:
			var foot := center + Vector3(7.2 * x, 0, -8.5 + i * 3.6)
			kit.beam(
				foot + Vector3.UP * 5.0, center + Vector3(4.4 * x, 13, -8.5 + i * 3.6), 0.5, stone
			)
	_front(kit, center + Vector3(0, 0, 8.1), stone)


func _front(kit: CityKit, at: Vector3, stone: String) -> void:
	var glass := kit.glow("rose", Color(1.0, 0.18, 0.3), 2.2)
	var second := kit.glow("rose_blue", Color(0.35, 0.3, 1.0), 2.2)
	for i in 12:
		var turn := TAU * i / 12.0
		var out := Vector3(cos(turn), sin(turn), 0)
		kit.sphere(
			at + Vector3(0, 11, 0) + out * 1.35,
			Vector3(0.62, 0.62, 0.15),
			glass if i % 2 else second
		)
	kit.sphere(at + Vector3(0, 11, 0), Vector3(1.2, 1.2, 0.2), glass)
	kit.box(
		at + Vector3(0, 2.2, 0.05),
		Vector3(2.4, 4.4, 0.3),
		kit.flat("wood", Color(0.22, 0.13, 0.08), 0.8),
		false
	)
	kit.gable(at + Vector3(0, 5.2, 0.1), Vector3(3.4, 1.8, 0.8), stone)
	kit.light(at + Vector3(0, 8, 3), Color(1.0, 0.25, 0.4), 3.0, 15.0)
