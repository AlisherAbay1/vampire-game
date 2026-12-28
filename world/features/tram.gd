class_name Tram
extends Express
## Призрачный трамвай: пустые горящие окна и звон, от которого толпа не разбегается.


func _lay_track(kit: CityKit, line: float, half: float) -> void:
	var steel := kit.flat("rail", Color(0.34, 0.34, 0.38), 0.25, 0.9)
	var iron := kit.flat("iron", Color(0.05, 0.05, 0.06), 0.5, 0.6)
	for side: float in [-0.75, 0.75]:
		kit.box(Vector3(line + side, 0.03, 0), Vector3(0.12, 0.06, half * 2.0), steel, false)
	kit.beam(Vector3(line, 5.6, -half), Vector3(line, 5.6, half), 0.02, iron)


func _dress(kit: CityKit) -> void:
	var paint := kit.flat("tram", Color(0.34, 0.02, 0.05), 0.35, 0.3)
	var cream := kit.flat("tram_top", Color(0.55, 0.48, 0.38), 0.6)
	var iron := kit.flat("iron", Color(0.05, 0.05, 0.06), 0.5, 0.6)
	var ghost := kit.glow("tram_window", Color(0.35, 1.0, 0.75), 2.2)
	var lamp := kit.glow("headlight", Color(1.0, 0.93, 0.75), 3.0)
	kit.box(Vector3(0, 0.95, 0), Vector3(2.5, 1.2, 12.4), paint, false)
	kit.box(Vector3(0, 2.1, 0), Vector3(2.3, 1.2, 12.0), ghost, false)
	kit.box(Vector3(0, 2.95, 0), Vector3(2.6, 0.5, 12.6), cream, false)
	kit.box(Vector3(0, 3.3, 0), Vector3(1.4, 0.3, 10.0), cream, false)
	for i in 9:
		for side: float in [-1.0, 1.0]:
			kit.box(
				Vector3(1.2 * side, 2.1, -6.0 + i * 1.5), Vector3(0.14, 1.3, 0.24), paint, false
			)
	for end: float in [-1.0, 1.0]:
		for side: float in [-0.8, 0.0, 0.8]:
			kit.sphere(Vector3(side, 1.1, 6.25 * end), Vector3(0.36, 0.36, 0.2), lamp)
		kit.box(Vector3(0, 0.4, 6.4 * end), Vector3(2.4, 0.4, 0.5), iron, false)
		for side: float in [-0.75, 0.75]:
			for wheel: float in [-0.7, 0.7]:
				kit.disc(Vector3(side, 0.4, 4.0 * end + wheel), 0.4, 0.16, iron)
	kit.beam(Vector3(0, 3.4, 1.0), Vector3(0, 5.6, -1.4), 0.05, iron)
	kit.light(Vector3(0, 1.4, 8.0), Color(1.0, 0.85, 0.55), 6.0, 18.0)
	kit.light(Vector3(0, 2.4, 0), Color(0.3, 1.0, 0.7), 3.0, 9.0)
