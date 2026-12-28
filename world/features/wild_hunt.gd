class_name WildHunt
extends Express
## Дикая охота: призрачные олени несутся по просеке и топчут всех подряд.

const HERD := 7
const STRIDE := 9.0

var _deer: Array[Node3D] = []


func _init() -> void:
	size = Vector3(6.0, 4.2, 18.0)
	speed = 25.0
	horn = &"hunt"
	color = Color(0.4, 1.0, 0.85)


## Просека из светящихся следов.
func _lay_track(kit: CityKit, line: float, half: float) -> void:
	for i in int(half * 2.0 / 3.0):
		var side := 0.8 if i % 2 else -0.8
		var step := Vector3(line + side, 0.03, -half + i * 3.0)
		kit.box(step, Vector3(0.26, 0.03, 0.5), GroveProps.shine(kit, 0, 1.2), false)


func _dress(kit: CityKit) -> void:
	for i in HERD:
		var deer := Node3D.new()
		var row := i / 2
		deer.position = Vector3((1.5 if i % 2 else -1.5) + (row % 2) * 0.8, 0, 7.0 - row * 4.6)
		var part := kit.moving(deer)
		_shape(part, 1.25 if i == 0 else 1.0)
		part.finish()
		_deer.append(deer)
	kit.light(Vector3(0, 2.6, 4.0), color, 6.0, 20.0)
	kit.light(Vector3(0, 2.6, -5.0), color, 4.0, 16.0)


func _process(_delta: float) -> void:
	if not visible:
		return
	var time := Time.get_ticks_msec() / 1000.0
	for i in _deer.size():
		var beat := time * STRIDE + i * 1.7
		_deer[i].position.y = absf(sin(beat)) * 0.8
		_deer[i].rotation.x = cos(beat) * 0.2


func _shape(kit: CityKit, scale_by: float) -> void:
	var ghost := kit.glow("hunt_ghost", Color(0.12, 0.5, 0.46), 0.9)
	var horn_glow := kit.glow("hunt_horn", Color(0.6, 1.0, 0.9), 3.0)
	var s := scale_by
	kit.sphere(Vector3(0, 1.7, 0) * s, Vector3(1.0, 1.1, 2.5) * s, ghost)
	kit.beam(Vector3(0, 1.9, 0.9) * s, Vector3(0, 3.0, 1.6) * s, 0.24 * s, ghost)
	kit.sphere(Vector3(0, 3.1, 1.9) * s, Vector3(0.46, 0.5, 1.0) * s, ghost)
	for side: float in [-1.0, 1.0]:
		kit.sphere(Vector3(0.2 * side, 3.2, 2.0) * s, Vector3.ONE * 0.16 * s, horn_glow)
		for front: float in [-1.0, 1.0]:
			var hip := Vector3(0.34 * side, 1.4, 0.85 * front) * s
			var knee := hip + Vector3(0, -0.6, 0.5 * front * side) * s
			kit.beam(hip, knee, 0.12 * s, ghost)
			kit.beam(knee, knee + Vector3(0, -0.7, -0.3 * front * side) * s, 0.07 * s, ghost)
		var root := Vector3(0.14 * side, 3.3, 1.7) * s
		var stem := root + Vector3(0.8 * side, 0.9, -0.3) * s
		kit.beam(root, stem, 0.06 * s, horn_glow)
		kit.beam(stem, stem + Vector3(0.1 * side, 0.8, 0.2) * s, 0.05 * s, horn_glow)
		kit.beam(stem, stem + Vector3(0.6 * side, 0.4, 0.3) * s, 0.05 * s, horn_glow)
		kit.beam(
			(root + stem) * 0.5,
			(root + stem) * 0.5 + Vector3(0.1 * side, 0.6, 0.4) * s,
			0.05 * s,
			horn_glow
		)
