class_name SpiresBlock
extends HellBlock
## Чёрные башни, соединённые мостами на высоте.


func build(kit: CityKit, center: Vector3) -> void:
	var tops: Array[Vector3] = []
	for at in _corners(center):
		var height := kit.rng.randf_range(10.0, 22.0)
		_tower(kit, at, height)
		tops.append(at + Vector3.UP * height)
	for pair: Array in [[0, 1], [2, 3]]:
		var from: Vector3 = tops[pair[0]]
		var to: Vector3 = tops[pair[1]]
		var level := minf(from.y, to.y) - 0.5
		var middle := (from + to) * 0.5
		middle.y = level
		kit.box(middle, Vector3(2.0, 0.5, 6.0), HellProps.rock(kit))
		HellProps.chain(kit, from + Vector3(1.2, 2, 0), to + Vector3(1.2, 2, 0))


func _tower(kit: CityKit, at: Vector3, height: float) -> void:
	var rock := HellProps.rock(kit)
	kit.box(at + Vector3.UP * height * 0.5, Vector3(5.6, height, 5.6), rock)
	kit.box(at + Vector3.UP * height, Vector3(6.6, 0.6, 6.6), rock)
	for turn in 4:
		var spin := Basis.from_euler(Vector3(0, turn * PI * 0.5, 0))
		var angles := Vector3(0, turn * PI * 0.5, 0)
		for i in int(height / 4.0):
			var slit := spin * Vector3(0, 2.6 + i * 4.0, 2.82)
			kit.box(at + slit, Vector3(0.5, 1.9, 0.08), HellProps.fire(kit), false, angles)
			var rib := spin * Vector3(1.9, 2.6 + i * 4.0, 2.9)
			kit.cone(at + rib, 0.35, 2.4, rock, angles + Vector3(0.5, 0, 0))
		var horn := spin * Vector3(3.0, height + 1.6, 3.0)
		kit.cone(at + horn, 0.55, 3.4, rock)
	kit.light(at + Vector3(0, 4, 0) + (Vector3.RIGHT * 4.0), HellProps.FIRE, 2.0, 11.0)
