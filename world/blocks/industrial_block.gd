class_name IndustrialBlock
extends CityBlock
## Промзона: кирпичные цеха, контейнеры, бочки.


func ground(kit: CityKit, center: Vector3) -> void:
	_pave(kit, center, kit.ground("yard", CityKit.Ground.ASPHALT, Color(0.13, 0.12, 0.12)))


func build(kit: CityKit, center: Vector3) -> void:
	for at in _corners(center):
		if kit.rng.randf() < 0.55:
			_hall(kit, at)
		else:
			_containers(kit, at)


func lamp_color() -> Color:
	return Color(1.0, 0.8, 0.35)


func _hall(kit: CityKit, at: Vector3) -> void:
	var height := kit.rng.randf_range(6.0, 10.0)
	kit.box(
		at + Vector3.UP * height * 0.5,
		Vector3(9, height, 9),
		kit.random_facade(CityKit.Facade.BRICK)
	)
	var roof := kit.flat("tin", Color(0.16, 0.17, 0.19), 0.5, 0.6)
	for i in 3:
		var place := at + Vector3(0, height + 0.8, -3 + i * 3.0)
		kit.gable(place, Vector3(3.0, 1.6, 9.0), roof, Vector3(0, PI * 0.5, 0))
	if kit.rng.randf() < 0.6:
		_chimney(kit, at + Vector3(2.8, height, 2.8), kit.rng.randf_range(8.0, 14.0))


func _chimney(kit: CityKit, at: Vector3, height: float) -> void:
	kit.cylinder(
		at + Vector3.UP * height * 0.5,
		0.75,
		height,
		kit.flat("chimney", Color(0.2, 0.11, 0.1), 0.95),
		false
	)
	kit.cylinder(
		at + Vector3.UP * height,
		0.9,
		0.5,
		kit.flat("tin", Color(0.16, 0.17, 0.19), 0.5, 0.6),
		false
	)
	kit.sphere(
		at + Vector3.UP * (height + 0.2),
		Vector3(1.2, 0.4, 1.2),
		kit.glow("ember", Color(1.0, 0.3, 0.05), 4.0)
	)


func _containers(kit: CityKit, at: Vector3) -> void:
	var colors: Array[Color] = [
		Color(0.4, 0.1, 0.06),
		Color(0.07, 0.2, 0.3),
		Color(0.35, 0.26, 0.06),
		Color(0.1, 0.24, 0.14)
	]
	for i in 2:
		for level in 1 + kit.rng.randi() % 3:
			var index := kit.rng.randi() % colors.size()
			var paint := kit.flat("container%d" % index, colors[index], 0.7, 0.3)
			var place := (
				at + Vector3(-1.9 + i * 3.8, 1.3 + level * 2.62, kit.rng.randf_range(-0.4, 0.4))
			)
			kit.box(place, Vector3(2.5, 2.6, 7.0), paint, true)
			for k in 11:
				for side: float in [-1.28, 1.28]:
					kit.box(
						place + Vector3(side, 0, -3.2 + k * 0.64),
						Vector3(0.08, 2.3, 0.22),
						paint,
						false
					)
	for i in 3:
		CityProps.barrel(
			kit, at + Vector3(kit.rng.randf_range(-3.5, 3.5), 0, 4.6 * (1 if i % 2 else -1))
		)
