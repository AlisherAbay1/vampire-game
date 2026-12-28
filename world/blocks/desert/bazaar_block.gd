class_name BazaarBlock
extends DesertBlock
## Базар: ряды лавок, натянутые навесы подбрасывают до крыш.

const LAUNCH := 16.0


func build(kit: CityKit, center: Vector3) -> void:
	_slabs(kit, center, 22.0)
	for x in 3:
		for z in 3:
			if x == 1 and z == 1:
				continue
			_stall(kit, center + Vector3(-7.4 + x * 7.4, 0, -7.4 + z * 7.4))
	var rug := kit.flat("rug", Color(0.36, 0.05, 0.09), 0.98)
	kit.box(center + Vector3.UP * 0.08, Vector3(4.6, 0.05, 4.6), rug, false)
	kit.box(center + Vector3.UP * 0.1, Vector3(3.6, 0.05, 3.6), DesertProps.gold(kit), false)
	kit.box(center + Vector3.UP * 0.12, Vector3(3.2, 0.05, 3.2), rug, false)
	DesertProps.torch(kit, center, 2.6)


func _stall(kit: CityKit, at: Vector3) -> void:
	var wood := kit.flat("palm_bark", Color(0.24, 0.15, 0.09), 0.95)
	kit.box(at + Vector3.UP * 0.5, Vector3(3.2, 1.0, 1.4), wood)
	for x: float in [-1.6, 1.6]:
		for z: float in [-1.5, 1.5]:
			kit.box(at + Vector3(x, 1.4, z), Vector3(0.14, 2.8, 0.14), wood, false)
	for i in 5:
		var good := at + Vector3(-1.2 + i * 0.6, 1.0, 0)
		if i % 2 == 0:
			DesertProps.pot(kit, good, 0.6)
		else:
			var spice := kit.flat("spice%d" % (i / 2), Color(0.75, 0.3 + i * 0.08, 0.04), 1.0)
			kit.cone(good + Vector3.UP * 0.25, 0.28, 0.5, spice)
	var cap := Node3D.new()
	cap.position = at + Vector3.UP * 2.8
	var cloth := DesertProps.cloth(kit)
	var part := kit.moving(cap)
	for i in 4:
		var strip := cloth if i % 2 == 0 else DesertProps.stone(kit)
		part.box(Vector3(-1.35 + i * 0.9, 0, 0), Vector3(0.9, 0.12, 3.6), strip, false)
	part.finish()
	kit.wall(at + Vector3.UP * 2.7, Vector3(3.6, 0.2, 3.6))
	kit.attach(Springboard.create(at + Vector3.UP * 2.9, 1.7, LAUNCH, cap))
