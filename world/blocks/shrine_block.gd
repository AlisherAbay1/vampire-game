class_name ShrineBlock
extends CityBlock
## Святилище: алые ворота, пагода, фонари и цветущая сакура.

const LACQUER := Color(0.55, 0.06, 0.05)


func ground(kit: CityKit, center: Vector3) -> void:
	_pave(kit, center, kit.ground("shrine", CityKit.Ground.TILES, Color(0.26, 0.25, 0.27)))


func build(kit: CityKit, center: Vector3) -> void:
	var petals := kit.foliage("sakura", Color(0.75, 0.3, 0.45))
	_pagoda(kit, center + Vector3(0, 0, -4.5))
	_torii(kit, center + Vector3(0, 0, 10))
	_torii(kit, center + Vector3(0, 0, 6.5))
	for side: float in [-1.0, 1.0]:
		CityProps.tree(kit, center + Vector3(8.5 * side, 0, 7), 6.0, petals)
		CityProps.tree(kit, center + Vector3(9.5 * side, 0, -8.5), 5.0, petals)
		for z: float in [3.5, 8.2]:
			_stone_lantern(kit, center + Vector3(4.2 * side, 0, z))


func lamp_color() -> Color:
	return Color(1.0, 0.45, 0.25)


func _torii(kit: CityKit, at: Vector3) -> void:
	var red := kit.flat("lacquer", LACQUER, 0.45)
	var black := kit.flat("tire", Color(0.02, 0.02, 0.02), 0.9)
	for side: float in [-1.0, 1.0]:
		kit.cylinder(at + Vector3(2.6 * side, 2.6, 0), 0.28, 5.2, red)
		kit.cylinder(at + Vector3(2.6 * side, 0.25, 0), 0.36, 0.5, black, false)
		kit.box(
			at + Vector3(2.2 * side, 5.55, 0),
			Vector3(3.2, 0.42, 0.6),
			red,
			false,
			Vector3(0, 0, 0.08 * side)
		)
		kit.box(
			at + Vector3(2.3 * side, 5.88, 0),
			Vector3(3.6, 0.22, 0.8),
			black,
			false,
			Vector3(0, 0, 0.08 * side)
		)
	kit.box(at + Vector3(0, 4.3, 0), Vector3(6.4, 0.34, 0.34), red, false)
	kit.box(at + Vector3(0, 4.9, 0), Vector3(0.5, 0.9, 0.2), black, false)


func _pagoda(kit: CityKit, at: Vector3) -> void:
	var red := kit.flat("lacquer", LACQUER, 0.45)
	var tiles := kit.flat("pagoda_roof", Color(0.06, 0.09, 0.11), 0.6)
	var paper := kit.glow("paper", Color(1.0, 0.62, 0.3), 1.3)
	var lantern := kit.glow("red_lantern", Color(1.0, 0.12, 0.08), 3.0)
	var base := 0.8
	kit.box(at + Vector3.UP * 0.4, Vector3(10, 0.8, 10), kit.flat("stone", Color(0.3, 0.28, 0.33)))
	for i in 4:
		var wide := 7.4 - i * 1.3
		var tall := 3.4 - i * 0.25
		kit.box(at + Vector3.UP * (base + tall * 0.5), Vector3(wide, tall, wide), paper, i == 0)
		for turn in 4:
			var spin := Basis.from_euler(Vector3(0, turn * PI * 0.5, 0))
			for k in 5:
				var post := spin * Vector3(wide * (k / 4.0 - 0.5), tall * 0.5, wide * 0.5)
				kit.box(at + Vector3.UP * base + post, Vector3(0.24, tall, 0.24), red, false)
			var corner := spin * Vector3(wide * 0.72, tall - 0.3, wide * 0.72)
			kit.sphere(at + Vector3.UP * base + corner, Vector3(0.45, 0.6, 0.45), lantern)
		base += tall
		kit.pyramid(at + Vector3.UP * (base + 0.75), wide * 1.12, 1.7, tiles)
		base += 0.6
	kit.cone(
		at + Vector3.UP * (base + 2.5),
		0.25,
		4.0,
		kit.flat("gold", Color(0.75, 0.52, 0.18), 0.35, 0.8)
	)
	kit.light(at + Vector3(0, 3.0, 6.5), Color(1.0, 0.45, 0.2), 3.0, 13.0)


func _stone_lantern(kit: CityKit, at: Vector3) -> void:
	var stone := kit.flat("stone", Color(0.3, 0.28, 0.33))
	kit.cylinder(at + Vector3.UP * 0.6, 0.18, 1.2, stone)
	kit.box(
		at + Vector3.UP * 1.45,
		Vector3(0.5, 0.5, 0.5),
		kit.glow("paper", Color(1.0, 0.62, 0.3), 1.3),
		false
	)
	kit.pyramid(at + Vector3.UP * 1.95, 0.6, 0.5, stone)
