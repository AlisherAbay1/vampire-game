class_name LavaBlock
extends HellBlock
## Озеро лавы с каменными островами. Лава обжигает, прыгать надо по камням.

const HALF := 8.0


func build(kit: CityKit, center: Vector3) -> void:
	var lava := kit.ground("lava", CityKit.Ground.LAVA, Color(1.0, 0.25, 0.03))
	kit.box(center + Vector3.UP * 0.1, Vector3(HALF * 2, 0.12, HALF * 2), lava, false)
	kit.attach(LavaPool.new().spread(center + Vector3.UP * 0.5, Vector2.ONE * HALF * 2.0))
	for side: float in [-1.0, 1.0]:
		kit.box(center + Vector3(side * HALF, 0.3, 0), Vector3(1.2, 0.6, 17.2), HellProps.rock(kit))
		kit.box(center + Vector3(0, 0.3, side * HALF), Vector3(17.2, 0.6, 1.2), HellProps.rock(kit))
	for i in 9:
		var at := center + Vector3((i % 3 - 1) * 4.8, 0, (i / 3 - 1) * 4.8)
		at += Vector3(kit.rng.randf_range(-0.7, 0.7), 0, kit.rng.randf_range(-0.7, 0.7))
		var height := kit.rng.randf_range(0.9, 5.0)
		var radius := kit.rng.randf_range(1.0, 1.6)
		kit.cylinder(at + Vector3.UP * height * 0.5, radius, height, HellProps.rock(kit))
	kit.light(center + Vector3.UP * 3.0, HellProps.FIRE, 5.0, 22.0)
