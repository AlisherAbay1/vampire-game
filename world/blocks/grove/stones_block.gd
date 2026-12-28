class_name StonesBlock
extends GroveBlock
## Круг стоячих камней, где когда-то кормили лес кровью. Здесь начинается игра.


func build(kit: CityKit, center: Vector3) -> void:
	for i in 10:
		var turn := TAU * (i + 0.5) / 10.0
		var out := Vector3(cos(turn), 0, sin(turn))
		var height := kit.rng.randf_range(3.6, 5.4)
		GroveProps.rune_stone(kit, center + out * 9.6, atan2(-out.x, -out.z), height, 0)
		if i % 3 == 1:
			var stone := kit.flat("grove_stone", Color(0.2, 0.22, 0.23), 0.9)
			var next := TAU * (i + 1.5) / 10.0
			var over := (out + Vector3(cos(next), 0, sin(next))) * 4.8 + Vector3.UP * 5.7
			var way := Vector3(0, -(turn + next) * 0.5 + PI * 0.5, 0)
			kit.box(center + over, Vector3(8.0, 0.9, 1.3), stone, true, way)
	var altar := center + Vector3(0, 0, -5.0)
	var rock := kit.flat("grove_stone", Color(0.2, 0.22, 0.23), 0.9)
	kit.cylinder(altar + Vector3.UP * 0.25, 2.9, 0.5, rock)
	kit.attach(BloodSpring.create(altar + Vector3.UP * 0.54, 2.4))
	for i in 5:
		GroveProps.buttons(kit, center + Vector3(-8.0 + i * 4.0, 0, 4.0 + (i % 2) * 4.0), 5, i)
