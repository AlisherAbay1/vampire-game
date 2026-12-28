class_name Locomotive
extends Express
## Портовый тепловоз без машиниста, за ним громыхают платформы с контейнерами.


func _init() -> void:
	size = Vector3(3.2, 4.4, 24.0)
	speed = 27.0
	horn = &"locomotive"
	color = Color(0.4, 1.0, 0.8)


func _lay_track(kit: CityKit, line: float, half: float) -> void:
	var steel := kit.flat("rail", Color(0.34, 0.34, 0.38), 0.25, 0.9)
	for side: float in [-0.85, 0.85]:
		kit.box(Vector3(line + side, 0.05, 0), Vector3(0.14, 0.1, half * 2.0), steel, false)
	for i in int(half / 1.1):
		var tie := Vector3(line, 0.02, -half + i * 2.2)
		kit.box(tie, Vector3(2.7, 0.05, 0.36), PortProps.wood(kit), false)


func _dress(kit: CityKit) -> void:
	var paint := kit.flat("loco", Color(0.05, 0.2, 0.18), 0.4, 0.4)
	var stripe := kit.flat("loco_stripe", Color(0.6, 0.42, 0.05), 0.5)
	var iron := kit.flat("iron", Color(0.05, 0.05, 0.06), 0.5, 0.6)
	var lamp := kit.glow("headlight", Color(1.0, 0.93, 0.75), 3.0)
	kit.box(Vector3(0, 1.0, 7.0), Vector3(2.9, 0.7, 9.6), iron, false)
	kit.box(Vector3(0, 2.3, 8.2), Vector3(2.4, 2.0, 6.6), paint, false)
	kit.box(Vector3(0, 2.8, 4.0), Vector3(2.9, 3.0, 2.4), paint, false)
	kit.box(
		Vector3(0, 3.5, 5.24),
		Vector3(2.3, 0.9, 0.1),
		kit.glow("cab", Color(0.4, 1.0, 0.8), 1.5),
		false
	)
	for i in 6:
		var way := Vector3(0, 0, 0.7 if i % 2 else -0.7)
		kit.box(Vector3(-1.0 + i * 0.4, 1.0, 11.86), Vector3(0.2, 0.6, 0.06), stripe, false, way)
	for side: float in [-0.8, 0.8]:
		kit.sphere(Vector3(side, 2.0, 11.5), Vector3(0.44, 0.44, 0.26), lamp)
	kit.sphere(Vector3(0, 3.1, 11.5), Vector3(0.6, 0.6, 0.3), lamp)
	for i in 2:
		var car := Vector3(0, 0, -1.6 - i * 6.8)
		kit.box(car + Vector3.UP * 1.0, Vector3(2.7, 0.4, 6.4), iron, false)
		PortProps.container(kit, car + Vector3.UP * 1.2, 0.0)
	for i in 8:
		for side: float in [-0.85, 0.85]:
			kit.disc(Vector3(side, 0.45, -10.4 + i * 2.9), 0.45, 0.18, iron)
	kit.light(Vector3(0, 2.4, 14.0), Color(1.0, 0.95, 0.8), 9.0, 26.0)
