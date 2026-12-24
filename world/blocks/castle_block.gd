class_name CastleBlock
extends GothicBlock
## Замок Дракулы в конце бульвара.


func build(kit: CityKit, center: Vector3) -> void:
	var wall := kit.facade(CityKit.Facade.GOTHIC, 1)
	var stone := kit.flat("dark_stone", Color(0.17, 0.15, 0.2), 0.95)
	var tiles := kit.flat("tiles1", Color(0.13, 0.07, 0.09), 0.85)
	kit.box(center + Vector3(0, 15, -2), Vector3(12, 30, 11), wall)
	_battlements(kit, center + Vector3(0, 30.4, -2), Vector2(12.6, 11.6), stone)
	kit.box(center + Vector3(0, 36, -2), Vector3(6, 13, 6), wall, false)
	kit.pyramid(center + Vector3(0, 50, -2), 5.0, 16, tiles)
	for x: float in [-1.0, 1.0]:
		_round_tower(kit, center + Vector3(8 * x, 0, 6), 2.6, 24.0, stone, tiles)
		_round_tower(kit, center + Vector3(8 * x, 0, -8), 2.9, 34.0, stone, tiles)
		kit.box(center + Vector3(8 * x, 6, -1), Vector3(2.2, 12, 12), stone)
		_battlements(kit, center + Vector3(8 * x, 12.3, -1), Vector2(2.6, 12), stone)
	var gate := center + Vector3(0, 0, 3.6)
	kit.box(
		gate + Vector3(0, 3, 0.1),
		Vector3(4, 6, 0.4),
		kit.flat("wood", Color(0.22, 0.13, 0.08), 0.8),
		false
	)
	kit.gable(gate + Vector3(0, 7, 0.3), Vector3(5.6, 2.4, 1.2), stone)
	for x: float in [-1.0, 1.0]:
		var fire := gate + Vector3(3.4 * x, 0, 2)
		kit.cylinder(fire + Vector3.UP * 0.8, 0.5, 1.6, stone)
		kit.cone(fire + Vector3.UP * 2.2, 0.45, 1.3, kit.glow("fire", Color(1.0, 0.25, 0.08), 5.0))
		kit.light(fire + Vector3.UP * 2.6, Color(1.0, 0.25, 0.1), 3.5, 14.0)
	kit.sphere(
		center + Vector3(0, 24, 3.6),
		Vector3(2.2, 2.2, 0.3),
		kit.glow("blood_gem", Color(1.0, 0.05, 0.12))
	)


func _round_tower(
	kit: CityKit, at: Vector3, radius: float, height: float, stone: String, tiles: String
) -> void:
	kit.cylinder(at + Vector3.UP * height * 0.5, radius, height, stone)
	kit.cylinder(at + Vector3.UP * height, radius * 1.2, 1.6, stone, false)
	kit.cone(at + Vector3.UP * (height + 5.5), radius * 1.35, 10.0, tiles)
	var window := kit.glow("castle_window", Color(1.0, 0.3, 0.12), 2.5)
	for i in 9:
		var turn := i * 2.4
		var out := Vector3(cos(turn), 0, sin(turn)) * radius
		var place := at + out + Vector3.UP * (5.0 + i * (height - 7.0) / 9.0)
		kit.box(place, Vector3(0.45, 1.3, 0.25), window, false, Vector3(0, PI * 0.5 - turn, 0))


func _battlements(kit: CityKit, at: Vector3, size: Vector2, stone: String) -> void:
	for side: float in [-0.5, 0.5]:
		for i in int(size.x / 1.6) + 1:
			kit.box(
				at + Vector3(-size.x * 0.5 + i * 1.6, 0.4, size.y * side),
				Vector3(0.9, 1.3, 0.5),
				stone,
				false
			)
		for i in int(size.y / 1.6) + 1:
			kit.box(
				at + Vector3(size.x * side, 0.4, -size.y * 0.5 + i * 1.6),
				Vector3(0.5, 1.3, 0.9),
				stone,
				false
			)
