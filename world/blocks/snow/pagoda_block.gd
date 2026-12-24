class_name PagodaBlock
extends SnowBlock
## Высокая пагода: по её ярусам можно подняться до самого верха.

const FLOORS := 6


func build(kit: CityKit, center: Vector3) -> void:
	var stone := kit.flat("stone", Color(0.3, 0.28, 0.33))
	kit.box(center + Vector3.UP * 0.5, Vector3(14, 1.0, 14), stone)
	var base := 1.0
	for i in FLOORS:
		var wide := 9.0 - i * 1.05
		SnowProps.timber_walls(kit, center + Vector3.UP * base, Vector3(wide, 3.0, wide))
		base += 3.0
		SnowProps.tiered_roof(kit, center + Vector3.UP * base, wide, 1.7)
		base += 0.75
	var gold := kit.flat("gold", Color(0.75, 0.52, 0.18), 0.35, 0.8)
	kit.cone(center + Vector3.UP * (base + 3.0), 0.3, 6.0, gold)
	for i in 5:
		kit.cylinder(center + Vector3.UP * (base + 2.0 + i * 0.6), 0.55, 0.12, gold, false)
	for side: float in [-1.0, 1.0]:
		SnowProps.torii(kit, center + Vector3(0, 0, 9.5 * side))
		SnowProps.pine(kit, center + Vector3(9.5 * side, 0, 8.0), 8.0)
		SnowProps.pine(kit, center + Vector3(9.5 * side, 0, -8.5), 9.5)
	kit.light(center + Vector3(0, 4.0, 7.0), Color(1.0, 0.4, 0.18), 3.0, 14.0)
