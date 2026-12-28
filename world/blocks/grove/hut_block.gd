class_name HutBlock
extends GroveBlock
## Избушка на курьих ножках за забором из черепов. По лесенке можно влезть на крышу.


func build(kit: CityKit, center: Vector3) -> void:
	var wood := kit.flat("hut_wood", Color(0.22, 0.15, 0.1), 0.95)
	var claw := kit.flat("hut_claw", Color(0.5, 0.33, 0.12), 0.7)
	var thatch := kit.flat("hut_thatch", Color(0.17, 0.15, 0.08), 1.0)
	var at := center + Vector3(0, 0, -1.6)
	for side: float in [-1.0, 1.0]:
		_leg(kit, at + Vector3(2.0 * side, 0, 0), claw)
	var body := at + Vector3.UP * 6.8
	kit.box(body, Vector3(7.4, 4.2, 6.4), wood)
	for level in 6:
		for side: float in [-1.0, 1.0]:
			var row := body + Vector3(0, -1.8 + level * 0.72, 0)
			kit.beam(
				row + Vector3(-4.2, 0, 3.2 * side), row + Vector3(4.2, 0, 3.2 * side), 0.34, wood
			)
			kit.beam(
				row + Vector3(3.7 * side, 0, -3.7), row + Vector3(3.7 * side, 0, 3.7), 0.34, wood
			)
	kit.gable(body + Vector3.UP * 4.2, Vector3(9.6, 4.4, 8.8), thatch)
	kit.box(
		body + Vector3(2.2, 5.2, -1.4),
		Vector3(1.0, 3.6, 1.0),
		kit.flat("grove_stone", Color(0.2, 0.22, 0.23))
	)
	kit.attach(Steam.create(body + Vector3(2.2, 7.4, -1.4), 0.7, Color(0.3, 0.6, 0.4)))
	var glow := kit.glow("hut_window", Color(1.0, 0.7, 0.2), 2.4)
	for side: float in [-1.0, 1.0]:
		var window := body + Vector3(1.9 * side, 0.4, 3.6)
		kit.box(window, Vector3(1.3, 1.3, 0.1), glow, false)
		kit.box(window + Vector3(0, 0, 0.06), Vector3(0.12, 1.4, 0.06), wood, false)
		kit.box(
			window + Vector3(1.0 * side, 0, 0.1),
			Vector3(0.6, 1.5, 0.1),
			claw,
			false,
			Vector3(0, 0.4 * side, 0)
		)
	kit.box(body + Vector3(0, -0.7, 3.6), Vector3(1.3, 2.4, 0.1), claw, false)
	kit.box(body + Vector3(0, -2.1, 4.4), Vector3(4.4, 0.3, 2.4), wood)
	kit.ramp(center + Vector3(0, 0, 10.4), body + Vector3(0, -2.0, 5.4), 1.8, wood)
	kit.light(body + Vector3(0, -0.4, 6.0), Color(1.0, 0.7, 0.25), 3.6, 15.0)
	for i in 22:
		var turn := TAU * (i + 0.5) / 22.0
		var post := center + Vector3(cos(turn), 0, sin(turn)) * 10.8
		if absf(turn - PI * 0.5) < 0.3:
			continue
		kit.box(post + Vector3.UP * 0.9, Vector3(0.16, 1.8, 0.16), wood)
		if i % 2:
			HellProps.skull(kit, post + Vector3.UP * 2.0, 0.5, PI * 0.5 - turn)


## Куриная нога: бедро, голень и три пальца с когтями.
func _leg(kit: CityKit, at: Vector3, claw: String) -> void:
	var foot := at + Vector3.UP * 0.4
	var knee := at + Vector3(0, 2.6, -1.2)
	kit.beam(foot, knee, 0.26, claw)
	kit.beam(knee, at + Vector3(0, 5.0, 0.3), 0.42, claw)
	kit.sphere(knee, Vector3.ONE * 0.85, claw)
	kit.wall(at + Vector3(0, 2.4, -0.4), Vector3(0.9, 4.8, 1.4))
	for turn: float in [-0.6, 0.0, 0.6, PI]:
		var out := Vector3(sin(turn), 0, cos(turn))
		var tip := foot + out * 1.7 + Vector3.DOWN * 0.25
		kit.beam(foot, tip, 0.2, claw)
		kit.sphere(
			tip, Vector3(0.44, 0.36, 0.44), kit.flat("grove_claw", Color(0.04, 0.03, 0.03), 0.4)
		)
