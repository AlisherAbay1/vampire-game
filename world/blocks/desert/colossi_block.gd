class_name ColossiBlock
extends DesertBlock
## Поваленный исполин: каменная голова царя, ладонь и ступни торчат из песка.


func build(kit: CityKit, center: Vector3) -> void:
	_head(kit, center + Vector3(-1.5, -0.6, -4.0))
	_hand(kit, center + Vector3(7.6, 0, 6.4))
	for side: float in [-1.0, 1.0]:
		var foot := center + Vector3(-7.4 + side * 1.6, 0, 7.4)
		kit.box(foot + Vector3.UP * 0.8, Vector3(2.4, 1.6, 5.0), DesertProps.stone(kit))
		kit.cylinder(foot + Vector3(0, 2.6, -1.4), 1.2, 3.6, DesertProps.stone(kit))
	kit.mound(center + Vector3(2.0, 0, -6.0), Vector3(18, 1.4, 9), DesertProps.sand(kit))
	_drift(kit, center, 4)


func _head(kit: CityKit, at: Vector3) -> void:
	var stone := DesertProps.stone(kit)
	var gold := DesertProps.gold(kit)
	var lapis := DesertProps.lapis(kit)
	kit.sphere(at + Vector3.UP * 5.0, Vector3(7.0, 9.0, 7.0), stone)
	kit.wall(at + Vector3.UP * 4.8, Vector3(5.6, 8.0, 5.6))
	kit.box(at + Vector3(0, 1.4, 1.8), Vector3(1.4, 3.6, 1.4), gold)
	kit.box(at + Vector3(0, 4.6, 3.6), Vector3(0.9, 2.0, 1.0), stone, false, Vector3(-0.2, 0, 0))
	kit.box(at + Vector3(0, 2.9, 3.1), Vector3(2.4, 0.5, 0.8), DesertProps.dark_stone(kit), false)
	for side: float in [-1.0, 1.0]:
		var eye := at + Vector3(1.5 * side, 5.7, 3.0)
		kit.sphere(eye, Vector3(1.6, 0.75, 0.7), DesertProps.runes(kit))
		kit.box(eye + Vector3(0, 0.75, 0.2), Vector3(2.0, 0.28, 0.6), lapis, false)
		# Полосатый платок спадает по бокам.
		for i in 7:
			var band := lapis if i % 2 == 0 else gold
			var strip := at + Vector3((3.4 + i * 0.28) * side, 8.0 - i * 1.1, 0.2)
			kit.box(strip, Vector3(1.5, 1.12, 6.4 - i * 0.2), band)
	for i in 5:
		var band := gold if i % 2 == 0 else lapis
		kit.box(at + Vector3(0, 9.0, 2.6 - i * 1.3), Vector3(6.6, 1.0, 1.32), band)
	kit.cone(at + Vector3(0, 10.4, 3.0), 0.4, 2.0, gold, Vector3(0.4, 0, 0))
	kit.light(at + Vector3(0, 5.5, 6.0), Color(0.2, 0.95, 0.85), 3.0, 14.0)


func _hand(kit: CityKit, at: Vector3) -> void:
	var stone := DesertProps.stone(kit)
	kit.box(at + Vector3.UP * 1.6, Vector3(3.6, 3.2, 1.6), stone, true, Vector3(0.2, 0.4, 0))
	for i in 4:
		var root := at + Vector3(-1.4 + i * 0.95, 3.0, 0.3)
		var bend := root + Vector3(0, 1.7 - absf(i - 1.4) * 0.25, 0.5)
		kit.beam(root, bend, 0.42, stone)
		kit.beam(bend, bend + Vector3(0, 0.9, 1.0), 0.36, stone)
	kit.beam(at + Vector3(2.0, 1.4, 0.2), at + Vector3(3.2, 2.9, 0.9), 0.45, stone)
