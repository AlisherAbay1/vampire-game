class_name WebBlock
extends GroveBlock
## Гнездо: между деревьями натянута паутина, в ней висят коконы, под ней лежит кладка.

const RINGS := 6
const SPOKES := 12


func build(kit: CityKit, center: Vector3) -> void:
	var silk := kit.glow("silk", Color(0.62, 0.72, 0.8), 0.35)
	for at in _corners(center):
		GroveProps.tree(kit, at, 14.0, 0.9)
	_web(kit, center + Vector3(0, 6.6, -6.0), 5.8, 0.0, silk)
	_web(kit, center + Vector3(-6.0, 6.4, 0), 5.4, PI * 0.5, silk)
	var pale := kit.flat("cocoon", Color(0.55, 0.57, 0.55), 0.85)
	for i in 7:
		var turn := i * 2.4
		var at := center + Vector3(cos(turn), 0, sin(turn)) * (2.0 + i * 0.7)
		var height := kit.rng.randf_range(3.2, 6.0)
		kit.beam(at + Vector3.UP * height, at + Vector3.UP * 10.0, 0.03, silk)
		kit.sphere(at + Vector3.UP * (height - 0.9), Vector3(0.9, 2.2, 0.9), pale)
	var egg := kit.glow("spider_egg", Color(0.55, 0.9, 0.35), 0.7)
	for i in 16:
		var turn := i * 2.4
		var at := center + Vector3(cos(turn), 0, sin(turn)) * sqrt(i) * 0.75
		var size := kit.rng.randf_range(0.7, 1.4)
		kit.sphere(at + Vector3.UP * size * 0.4, Vector3(size, size * 1.2, size), egg)
	kit.light(center + Vector3.UP * 2.0, Color(0.6, 1.0, 0.4), 3.0, 12.0)


func _web(kit: CityKit, at: Vector3, radius: float, turn: float, silk: String) -> void:
	var spin := Basis.from_euler(Vector3(0, turn, 0))
	for i in SPOKES:
		var here := TAU * i / SPOKES
		var next := TAU * (i + 1) / SPOKES
		var out := spin * Vector3(cos(here), sin(here), 0)
		var beside := spin * Vector3(cos(next), sin(next), 0)
		kit.beam(at, at + out * radius * 1.15, 0.025, silk)
		for ring in RINGS:
			var away := radius * (ring + 1.0) / RINGS
			var sag := (out + beside) * 0.5 * away * 0.93
			kit.beam(at + out * away, at + sag, 0.018, silk)
			kit.beam(at + sag, at + beside * away, 0.018, silk)
