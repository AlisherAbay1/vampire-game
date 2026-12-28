class_name FarmhouseBlock
extends FarmBlock
## Старый дом с верандой, во всех окнах свет, но дома никого.


func build(kit: CityKit, center: Vector3) -> void:
	_lawn(kit, center)
	var at := center + Vector3(0, 0, -3.0)
	var boards := kit.flat("boards", Color(0.34, 0.33, 0.33), 0.95)
	var white := FarmProps.white(kit)
	var tiles := kit.flat("shingle", Color(0.13, 0.1, 0.1), 0.95)
	kit.box(at + Vector3.UP * 3.4, Vector3(13.0, 6.8, 9.0), boards)
	kit.gable(at + Vector3.UP * 8.9, Vector3(10.2, 4.4, 14.4), tiles, Vector3(0, PI * 0.5, 0))
	kit.box(at + Vector3(3.6, 5.6, 4.0), Vector3(4.6, 11.0, 3.0), boards)
	kit.gable(at + Vector3(3.6, 12.6, 3.6), Vector3(5.4, 3.2, 5.0), tiles)
	kit.box(
		at + Vector3(-4.0, 9.0, -2.0),
		Vector3(1.4, 7.0, 1.4),
		kit.random_facade(CityKit.Facade.BRICK)
	)
	kit.attach(Steam.create(at + Vector3(-4.0, 13.0, -2.0), 0.9, Color(0.4, 0.36, 0.4)))
	var porch := at + Vector3(0, 0, 6.2)
	kit.box(porch + Vector3.UP * 0.25, Vector3(13.0, 0.5, 3.4), FarmProps.wood(kit))
	kit.box(porch + Vector3(0, 3.5, 0.3), Vector3(13.6, 0.24, 4.2), tiles)
	for i in 6:
		kit.box(porch + Vector3(-6.2 + i * 2.48, 1.9, 1.5), Vector3(0.22, 3.2, 0.22), white, false)
	kit.stairs(
		porch + Vector3(0, 0, 3.2), porch + Vector3(0, 0.5, 1.7), 2.6, FarmProps.wood(kit), 0.25
	)
	var glow := kit.glow("farm_window", Color(1.0, 0.66, 0.28), 1.7)
	var spots: Array[Vector3] = [
		Vector3(-4.4, 2.2, 4.55),
		Vector3(-1.6, 2.2, 4.55),
		Vector3(-4.4, 5.4, 4.55),
		Vector3(-1.6, 5.4, 4.55),
		Vector3(3.6, 5.4, 5.55),
		Vector3(3.6, 9.0, 5.55)
	]
	for spot in spots:
		kit.box(at + spot, Vector3(1.5, 2.0, 0.06), white, false)
		kit.box(at + spot + Vector3(0, 0, 0.04), Vector3(1.2, 1.7, 0.06), glow, false)
		kit.box(at + spot + Vector3(0, 0, 0.08), Vector3(0.1, 1.7, 0.06), white, false)
	for side: float in [-1.0, 1.0]:
		var edge := 11.4 * side
		FarmProps.fence(kit, center + Vector3(edge, 0, -11.4), center + Vector3(edge, 0, 11.4))
		FarmProps.fence(kit, center + Vector3(3.0 * side, 0, 11.4), center + Vector3(edge, 0, 11.4))
		CityProps.tree(kit, center + Vector3(9.2 * side, 0, 7.4), 7.5)
	FarmProps.pumpkin(kit, porch + Vector3(-3.0, 0.5, 0.6), 0.8)
	FarmProps.pumpkin(kit, porch + Vector3(2.4, 0.5, 0.8), 0.6)
	kit.light(porch + Vector3(0, 2.6, 1.0), Color(1.0, 0.66, 0.28), 3.0, 13.0)
