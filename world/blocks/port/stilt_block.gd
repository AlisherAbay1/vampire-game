class_name StiltBlock
extends PortBlock
## Рыбацкие лачуги на сваях: под настилом плещется вода, на верёвках сохнут сети.

const HOLE := Vector2(20.0, 20.0)


func foundation(kit: CityKit, center: Vector3, street: String) -> void:
	Basin.dig(kit, center, Vector2.ONE * PITCH, HOLE, street, PortProps.concrete(kit))


func ground(_kit: CityKit, _center: Vector3) -> void:
	pass


func build(kit: CityKit, center: Vector3) -> void:
	_flood(kit, center, HOLE)
	PortProps.pier(kit, center, Vector2(4.0, 22.0))
	PortProps.pier(kit, center, Vector2(22.0, 4.0))
	for at in _corners(center):
		_shack(kit, at, (at - center).sign())
	var net := kit.flat("net", Color(0.3, 0.33, 0.28), 1.0)
	for i in 5:
		var from := center + Vector3(-2.4, 3.2 - i * 0.45, 9.0)
		kit.beam(from, from + Vector3(4.8, 0, 0), 0.025, net)
		var knot := center + Vector3(-2.4 + i * 1.2, 1.4, 9.0)
		kit.beam(knot, knot + Vector3.UP * 1.8, 0.025, net)
	CityProps.boat(kit, center + Vector3(5.6, -0.1, 9.2), 0.3, PortProps.wood(kit), 4.0)


func _shack(kit: CityKit, at: Vector3, out: Vector3) -> void:
	var boards := kit.flat("shack%d" % (kit.rng.randi() % 2), Color(0.2, 0.2, 0.19), 0.9)
	var roof := kit.flat("roof_tin", Color(0.16, 0.19, 0.2), 0.45, 0.5)
	var floor_at := at - out * 1.0
	PortProps.pier(kit, floor_at, Vector2(8.0, 8.0))
	var height := kit.rng.randf_range(3.2, 4.4)
	kit.box(floor_at + Vector3.UP * height * 0.5, Vector3(5.4, height, 5.4), boards)
	var tilt := Vector3(0, PI * 0.5 * (kit.rng.randi() % 2), 0)
	kit.gable(floor_at + Vector3.UP * (height + 1.0), Vector3(6.6, 2.0, 6.8), roof, tilt)
	var glow := kit.glow("shack_window", Color(1.0, 0.7, 0.35), 1.8)
	for side: float in [-1.0, 1.0]:
		var window := floor_at + Vector3(1.4 * side, 1.9, 2.74 * -out.z)
		kit.box(window, Vector3(0.9, 0.9, 0.08), glow, false)
		kit.box(
			floor_at + Vector3(1.4 * side, 1.9, 2.74 * out.z), Vector3(0.9, 0.9, 0.08), glow, false
		)
		for post: float in [-1.0, 1.0]:
			var corner := floor_at + Vector3(2.7 * side, height * 0.5, 2.7 * post)
			kit.box(corner, Vector3(0.26, height, 0.26), PortProps.wood(kit), false)
		for level in 4:
			var board := floor_at + Vector3(0, 0.5 + level * 0.9, 2.72 * side)
			kit.box(board, Vector3(5.4, 0.1, 0.06), PortProps.wood(kit), false)
	kit.light(floor_at + Vector3(0, 2.2, -4.0 * out.z), Color(1.0, 0.7, 0.35), 1.6, 9.0)
	CityProps.barrel(kit, floor_at + Vector3(-3.3, 0.1, -3.3 * out.z))
