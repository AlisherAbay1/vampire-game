class_name SandWorm
extends Express
## Песчаный червь: плывёт под улицей, выгибаясь над песком, и глотает всех на пути.

const RINGS := 16
const GAP := 1.9
const GIRTH := 1.9

var _rings: Array[Node3D] = []
var _time := 0.0


func _init() -> void:
	size = Vector3(4.2, 4.4, RINGS * GAP)
	speed = 23.0
	horn = &"rumble"
	color = Color(1.0, 0.55, 0.2)


func _lay_track(kit: CityKit, line: float, half: float) -> void:
	for i in int(half / 5.0):
		var at := Vector3(line, 0, -half + i * 10.0 + 5.0)
		kit.cylinder(at + Vector3.UP * 0.03, 1.5, 0.05, DesertProps.dark_stone(kit), false)


func _dress(kit: CityKit) -> void:
	var hide := kit.flat("worm", Color(0.34, 0.16, 0.13), 0.6)
	var plate := kit.flat("worm_plate", Color(0.5, 0.32, 0.2), 0.5)
	for i in RINGS:
		var ring := Node3D.new()
		var part := kit.moving(ring)
		var girth := GIRTH * (1.0 - 0.75 * pow(float(i) / RINGS, 2.0))
		part.sphere(Vector3.ZERO, Vector3(2.0, 2.0, 2.2) * girth, hide)
		part.sphere(Vector3(0, girth * 0.35, 0), Vector3(1.8, 1.6, 1.3) * girth, plate)
		part.cone(Vector3(0, girth * 1.25, -0.2), girth * 0.25, girth * 0.8, plate)
		if i == 0:
			_mouth(part, girth)
		part.finish()
		_rings.append(ring)


func _mouth(kit: CityKit, girth: float) -> void:
	var gullet := kit.glow("worm_maw", Color(1.0, 0.25, 0.05), 2.0)
	kit.sphere(Vector3(0, 0, girth * 0.75), Vector3(1.5, 1.5, 0.9) * girth, gullet)
	for i in 14:
		var turn := TAU * i / 14.0
		var out := Vector3(cos(turn), sin(turn), 0)
		var tooth := out * girth * 0.72 + Vector3(0, 0, girth * 1.25)
		kit.cone(tooth, 0.2, 1.1, HellProps.bone(kit), Vector3(PI * 0.5, 0, 0) - out * 0.5)
	kit.light(Vector3(0, 0, girth * 2.0), Color(1.0, 0.4, 0.1), 5.0, 14.0)


func _process(delta: float) -> void:
	if not visible:
		return
	_time += delta
	for i in RINGS:
		var wave := _time * 5.0 - i * 0.55
		var height := 1.5 + sin(wave) * 1.5 if i > 0 else 1.9
		_rings[i].position = Vector3(sin(wave * 0.5) * 0.4, height, (RINGS * 0.5 - i) * GAP)
	if Engine.get_process_frames() % 6 == 0:
		var foot := Vector3(global_position.x, 0.2, global_position.z)
		Fx.dust(get_parent(), foot, 2.6, Color(0.75, 0.52, 0.32))
