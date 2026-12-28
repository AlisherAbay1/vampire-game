class_name LogBlock
extends GroveBlock
## Поваленный исполин: внутри полого ствола можно пробежать, по спине пройти поверху.

const LENGTH := 20.0
const RADIUS := 3.4
const STAVES := 12


func build(kit: CityKit, center: Vector3) -> void:
	var bark := GroveProps.bark(kit)
	var core := kit.flat("log_core", Color(0.3, 0.2, 0.12), 0.95)
	var wide := TAU * RADIUS / STAVES + 0.16
	for i in STAVES:
		var turn := TAU * (i + 0.5) / STAVES
		var out := Vector3(cos(turn), sin(turn), 0)
		if out.y < -0.8:
			continue
		var at := center + out * RADIUS + Vector3.UP * (RADIUS - 0.7)
		var angles := Vector3(0, 0, turn)
		kit.box(at, Vector3(0.7, wide, LENGTH), bark, true, angles)
		kit.box(at - out * 0.34, Vector3(0.08, wide * 0.96, LENGTH + 0.1), core, false, angles)
	var top := center + Vector3.UP * (RADIUS * 2.0 - 0.36)
	kit.box(top, Vector3(3.6, 0.2, LENGTH - 1.0), GroveProps.moss(kit), false)
	kit.ramp(center + Vector3(9.6, 0, -5.0), top + Vector3(1.0, 0.1, -5.0), 2.2, bark)
	for i in 6:
		var spot := top + Vector3(-1.2 + (i % 3) * 1.2, 0.1, -8.0 + i * 3.2)
		GroveProps.buttons(kit, spot, 5, i)
	for i in 3:
		var side := 1.0 if i % 2 else -1.0
		GroveProps.buttons(kit, center + Vector3(1.8 * side, 0, -6.0 + i * 6.0), 5, i)
	kit.light(center + Vector3.UP * 3.0, GroveProps.TEAL, 3.0, 12.0)
	GroveProps.mushroom(kit, center + Vector3(-7.8, 0, 3.0), 3.4, 2.8, kit.rng.randi())
	GroveProps.tree(kit, center + Vector3(-8.0, 0, -8.0), 12.0)
	GroveProps.tree(kit, center + Vector3(8.4, 0, 7.4), 13.0)
	GroveProps.ferns(kit, center + Vector3(7.0, 0, 0), 3.4, 12)
