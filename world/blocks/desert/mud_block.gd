class_name MudBlock
extends DesertBlock
## Глинобитный город: плоские крыши разной высоты и мостки между ними.

const MUD: Array[Color] = [Color(0.44, 0.28, 0.18), Color(0.5, 0.35, 0.23), Color(0.38, 0.23, 0.16)]


func build(kit: CityKit, center: Vector3) -> void:
	var tops: Array[Vector3] = []
	for at in _corners(center):
		tops.append(_house(kit, at, (at - center).sign()))
	var wood := kit.flat("palm_bark", Color(0.24, 0.15, 0.09), 0.95)
	for pair: Array in [[0, 1], [2, 3], [0, 2]]:
		var from: Vector3 = tops[pair[0]]
		var to: Vector3 = tops[pair[1]]
		if absf(from.y - to.y) < 3.2:
			var way := (to - from) * Vector3(1, 0, 1)
			var gap := way.normalized() * 3.4
			kit.ramp(from + gap, to - gap, 1.4, wood, 0.2)
	_drift(kit, center, 4)


func _house(kit: CityKit, at: Vector3, out: Vector3) -> Vector3:
	var rng := kit.rng
	var tone := rng.randi() % MUD.size()
	var mud := kit.flat("mud%d" % tone, MUD[tone], 0.98)
	var glow := kit.glow("mud_window", Color(1.0, 0.6, 0.22), 1.6)
	var wood := kit.flat("palm_bark", Color(0.24, 0.15, 0.09), 0.95)
	var height := rng.randf_range(4.0, 6.4)
	var wide := rng.randf_range(7.4, 8.8)
	kit.box(at + Vector3.UP * height * 0.5, Vector3(wide, height, wide), mud)
	var top := at + Vector3.UP * height
	for side: float in [-1.0, 1.0]:
		var edge := wide * 0.5 - 0.15
		kit.box(top + Vector3(edge * side, 0.3, 0), Vector3(0.3, 0.6, wide), mud)
		kit.box(top + Vector3(0, 0.3, edge * side), Vector3(wide, 0.6, 0.3), mud)
	for i in 5:
		var stub := top + Vector3(-wide * 0.4 + i * wide * 0.2, -0.7, 0)
		kit.beam(stub + Vector3(0, 0, -wide * 0.58), stub + Vector3(0, 0, wide * 0.58), 0.12, wood)
	var face := at + Vector3(0, 0, out.z * (wide * 0.5 + 0.03))
	kit.box(face + Vector3.UP * 1.2, Vector3(1.4, 2.4, 0.1), wood, false)
	for side: float in [-1.0, 1.0]:
		if rng.randf() < 0.8:
			var window := face + Vector3(wide * 0.3 * side, height * 0.62, 0)
			kit.box(window, Vector3(0.8, 1.1, 0.1), glow, false)
	if rng.randf() < 0.55:
		var room := top + Vector3(-out.x * wide * 0.2, 1.4, -out.z * wide * 0.2)
		kit.box(room, Vector3(wide * 0.5, 2.8, wide * 0.5), mud)
		if rng.randf() < 0.5:
			kit.sphere(room + Vector3.UP * 1.3, Vector3(0.52, 0.5, 0.52) * wide, mud)
	var cloth := DesertProps.cloth(kit)
	var awning := face + Vector3(0, 2.9, out.z * 1.1)
	kit.box(awning, Vector3(3.2, 0.1, 2.4), cloth, false, Vector3(0.2 * out.z, 0, 0))
	return top
