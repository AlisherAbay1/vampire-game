class_name ShrineHillBlock
extends SnowBlock
## Священная гора на четыре квартала: под сотней алых ворот лестница ведёт к храму,
## у которого бьёт источник крови.

const HEIGHT := 14.0
const PLATEAU := 9.0
const FOOT := 28.5


func span() -> Vector2i:
	return Vector2i(2, 2)


func open_points() -> Array[Vector3]:
	return [Vector3(-24, 0.1, 27), Vector3(24, 0.1, 27), Vector3(0, 0.1, 28)]


func build(kit: CityKit, center: Vector3) -> void:
	var rock := kit.masonry("hill_rock", Color(0.2, 0.22, 0.28))
	var snow := SnowProps.snow(kit)
	var stone := kit.flat("castle_base", Color(0.2, 0.21, 0.26), 0.95)
	var peak := center + Vector3(0, 0, -6.0)
	for i in 5:
		var level := i * HEIGHT / 5.0
		var wide := lerpf(50.0, PLATEAU * 2.0, i / 4.0)
		kit.box(peak + Vector3.UP * (level + 1.4), Vector3(wide, 2.8, wide * 0.86), rock)
		kit.box(peak + Vector3.UP * (level + 2.75), Vector3(wide, 0.24, wide * 0.86), snow)
		for side: float in [-1.0, 1.0]:
			for k in 3:
				var along := kit.rng.randf_range(-0.4, 0.4) * wide
				var at := peak + Vector3(side * wide * 0.5, level + 1.0, along * 0.86)
				kit.sphere(at, Vector3(3.6, 3.4, 5.0) * kit.rng.randf_range(0.7, 1.2), rock)
				kit.sphere(at + Vector3.UP * 1.3, Vector3(3.4, 1.4, 4.6), snow)
		if i < 4:
			for side: float in [-1.0, 1.0]:
				var spot := Vector3(side * (wide * 0.5 - 3.2), level + 2.8, -wide * 0.3)
				SnowProps.pine(kit, peak + spot, kit.rng.randf_range(6.0, 9.0))
				spot.z = wide * 0.32
				SnowProps.pine(kit, peak + spot, kit.rng.randf_range(5.0, 8.0))
	var foot := center + Vector3(0, 0, FOOT)
	var top := peak + Vector3(0, HEIGHT, PLATEAU * 0.86)
	kit.stairs(foot, top, 5.0, stone)
	for i in 9:
		SnowProps.torii(kit, foot.lerp(top, (i + 0.3) / 9.0) + Vector3.DOWN * 0.3, 0.95)
	_temple(kit, peak + Vector3.UP * HEIGHT)


func _temple(kit: CityKit, at: Vector3) -> void:
	var hall := at + Vector3(0, 0, -3.2)
	SnowProps.timber_walls(kit, hall, Vector3(9.0, 3.6, 6.0))
	SnowProps.tiered_roof(kit, hall + Vector3.UP * 3.6, 8.6, 3.4)
	for side: float in [-1.0, 1.0]:
		SnowProps.stone_lantern(kit, at + Vector3(4.0 * side, 0, 5.0), Color(0.5, 0.75, 1.0))
		SnowProps.paper_lantern(kit, hall + Vector3(3.2 * side, 2.7, 3.4), 0.7)
	var stone := kit.flat("stone", Color(0.3, 0.28, 0.33))
	var spring := at + Vector3(0, 0, 3.0)
	kit.cylinder(spring + Vector3.UP * 0.2, 1.9, 0.4, stone, false)
	kit.attach(BloodSpring.create(spring + Vector3.UP * 0.44, 1.7))
