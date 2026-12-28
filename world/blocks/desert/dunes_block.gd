class_name DunesBlock
extends DesertBlock
## Дюны: пологие гребни, из которых торчат рёбра зверей и верхушки затонувших в песке домов.


func build(kit: CityKit, center: Vector3) -> void:
	var sand := DesertProps.sand(kit)
	for i in 6:
		var turn := i * 2.4 + kit.rng.randf()
		var at := center + Vector3(cos(turn), 0, sin(turn)) * (2.0 + i * 1.5)
		var size := kit.rng.randf_range(9.0, 14.0)
		kit.mound(at, Vector3(size * 1.3, kit.rng.randf_range(1.2, 2.6), size * 0.8), sand)
	var bone := HellProps.bone(kit)
	var ribs := center + Vector3(kit.rng.randf_range(-3, 3), 0.6, kit.rng.randf_range(-3, 3))
	for i in 6:
		for side: float in [-1.0, 1.0]:
			var root := ribs + Vector3(1.8 * side, 0, -3.6 + i * 1.5)
			var bend := root + Vector3(0.9 * side, 2.2, 0)
			kit.beam(root, bend, 0.2, bone)
			kit.beam(bend, ribs + Vector3(0.7 * side, 3.6, -3.4 + i * 1.5), 0.14, bone)
	HellProps.skull(kit, ribs + Vector3(0, -0.2, 6.6), 2.0, kit.rng.randf_range(-0.4, 0.4))
	DesertProps.column(kit, center + Vector3(8.6, -3.0, -7.4), 1.0, 7.0)
	_geyser(kit, center + Vector3(-7.0, 0, 7.4))


## Песок проваливается и выстреливает вверх.
func _geyser(kit: CityKit, at: Vector3) -> void:
	kit.cylinder(at + Vector3.UP * 0.04, 2.3, 0.05, DesertProps.dark_stone(kit), false)
	for i in 9:
		var turn := TAU * i / 9.0
		var size := kit.rng.randf_range(0.5, 1.1)
		var stone := at + Vector3(cos(turn), 0, sin(turn)) * 2.7
		kit.sphere(stone, Vector3(size, size * 0.8, size), DesertProps.stone(kit))
	kit.attach(Geyser.create(at, Matter.Kind.EARTH, Color(0.9, 0.62, 0.34), Color(1.0, 0.85, 0.55)))
