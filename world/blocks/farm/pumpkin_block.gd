class_name PumpkinBlock
extends FarmBlock
## Бахча тыкв-великанов: упругие макушки подбрасывают вампира.

const LAUNCH := 19.0


func build(kit: CityKit, center: Vector3) -> void:
	_giant(kit, center + Vector3(-4.6, 0, -4.4), 6.4, 0.5)
	_giant(kit, center + Vector3(5.8, 0, 0.6), 4.6, -0.6)
	_giant(kit, center + Vector3(-3.4, 0, 6.8), 3.4, 0.2)
	for i in 14:
		var turn := i * 2.4
		var at := center + Vector3(cos(turn), 0, sin(turn)) * (3.0 + sqrt(i) * 2.0)
		FarmProps.pumpkin(kit, at, kit.rng.randf_range(0.6, 1.3), kit.rng.randf() * TAU, i % 3 == 0)
	var vine := kit.flat("pumpkin_stem", Color(0.17, 0.2, 0.07), 0.95)
	for i in 10:
		var turn := TAU * i / 10.0
		var from := center + Vector3(cos(turn), 0.05, sin(turn)) * 10.0
		var to := center + Vector3(cos(turn + 0.9), 0.05, sin(turn + 0.9)) * 5.0
		var middle := (from + to) * 0.5 + Vector3.UP * 0.6
		kit.beam(from, middle, 0.09, vine)
		kit.beam(middle, to, 0.09, vine)


func _giant(kit: CityKit, at: Vector3, size: float, turn: float) -> void:
	var body := Node3D.new()
	body.position = at
	var part := kit.moving(body)
	FarmProps.pumpkin(part, Vector3.ZERO, size, turn)
	part.finish()
	kit.cylinder(at + Vector3.UP * size * 0.38, size * 0.44, size * 0.76, FarmProps.dirt(kit))
	kit.light(at + Vector3(0, size * 0.4, size * 0.8), FarmProps.FIRE, 3.6, size * 2.4 + 3.0)
	kit.attach(Springboard.create(at + Vector3.UP * size * 0.8, size * 0.4, LAUNCH, body))
