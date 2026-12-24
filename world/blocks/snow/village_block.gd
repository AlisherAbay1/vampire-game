class_name VillageBlock
extends SnowBlock
## Деревенские дома под толстыми снежными крышами.


func build(kit: CityKit, center: Vector3) -> void:
	for at in _corners(center):
		if kit.rng.randf() < 0.14:
			SnowProps.pine(kit, at, 9.0)
			SnowProps.pine(kit, at + Vector3(2.2, 0, 1.5), 6.0)
		else:
			_house(kit, at)
	_drifts(kit, center, 5)


func _house(kit: CityKit, at: Vector3) -> void:
	var rng := kit.rng
	var size := Vector3(rng.randf_range(6.8, 8.2), rng.randf_range(3.4, 4.4), 7.4)
	var base := 0.0
	# Часть домов двухэтажные, со ступенью крыши между этажами.
	if rng.randf() < 0.55:
		SnowProps.timber_walls(kit, at, size)
		SnowProps.tiered_roof(kit, at + Vector3.UP * size.y, size.x * 0.96, 1.5)
		base = size.y + 0.9
		size = Vector3(size.x * 0.74, 3.2, size.z * 0.74)
	SnowProps.timber_walls(kit, at + Vector3.UP * base, size)
	var turn := PI * 0.5 * (rng.randi() % 2)
	var tall := size.x * 0.55
	var top := at + Vector3.UP * (base + size.y + tall * 0.5)
	var plan := Vector3(size.x + 1.8, tall, size.z + 1.6)
	var angles := Vector3(0, turn, 0)
	kit.gable(top, plan, kit.flat("thatch", Color(0.15, 0.11, 0.08), 1.0), angles)
	kit.gable(
		top + Vector3.UP * 0.32, plan * Vector3(0.97, 0.98, 1.02), SnowProps.snow(kit), angles
	)
	for side: float in [-1.0, 1.0]:
		SnowProps.paper_lantern(
			kit, at + Vector3(size.x * 0.4 * side, base + size.y - 0.8, size.z * 0.5 + 0.5)
		)
	kit.light(at + Vector3(0, base + 2.2, size.z * 0.5 + 1.2), Color(1.0, 0.5, 0.22), 1.6, 9.0)
