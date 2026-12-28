class_name Harvester
extends Express
## Бешеный комбайн: никем не управляемый, крутит ножами и косит всё на дороге.


func _init() -> void:
	size = Vector3(5.6, 4.0, 8.0)
	speed = 20.0
	damage = 30.0
	horn = &"harvester"
	color = Color(1.0, 0.45, 0.1)


## Колея из двух вдавленных полос.
func _lay_track(kit: CityKit, line: float, half: float) -> void:
	var mud := kit.flat("rut", Color(0.07, 0.045, 0.035), 1.0)
	for side: float in [-1.6, 1.6]:
		kit.box(Vector3(line + side, 0.02, 0), Vector3(0.9, 0.03, half * 2.0), mud, false)


func _dress(kit: CityKit) -> void:
	var red := FarmProps.red(kit)
	var tin := FarmProps.tin(kit)
	var tire := kit.flat("tire", Color(0.02, 0.02, 0.02), 0.9)
	var fire := kit.glow("pumpkin_fire", FarmProps.FIRE, 4.0)
	kit.box(Vector3(0, 2.1, -1.0), Vector3(3.2, 2.2, 5.6), red, false)
	kit.box(
		Vector3(0, 3.6, 1.0),
		Vector3(2.4, 1.6, 1.8),
		kit.glow("cab", Color(1.0, 0.3, 0.1), 1.2),
		false
	)
	kit.box(Vector3(0, 4.5, 1.0), Vector3(2.8, 0.2, 2.2), red, false)
	kit.cylinder(Vector3(1.0, 4.4, -2.0), 0.16, 2.2, tin, false)
	for side: float in [-1.0, 1.0]:
		kit.disc(Vector3(1.8 * side, 1.1, 1.0), 1.1, 0.7, tire)
		kit.disc(Vector3(1.6 * side, 0.7, -3.0), 0.7, 0.5, tire)
		kit.sphere(Vector3(1.1 * side, 2.6, 1.9), Vector3(0.5, 0.5, 0.3), fire)
		kit.box(Vector3(2.7 * side, 1.1, 3.2), Vector3(0.16, 1.8, 2.0), red, false)
	kit.box(Vector3(0, 0.5, 2.6), Vector3(5.4, 0.7, 0.9), red, false)
	var reel := Spinner.create(Vector3(0, 1.3, 3.6), Vector3(9.0, 0, 0))
	var part := kit.moving(reel)
	part.beam(Vector3(-2.7, 0, 0), Vector3(2.7, 0, 0), 0.14, tin)
	for i in 6:
		var turn := TAU * i / 6.0
		var out := Vector3(0, sin(turn), cos(turn))
		part.box(out * 1.05, Vector3(5.3, 0.12, 0.3), tin, false, Vector3(-turn, 0, 0))
		for k in 7:
			part.cone(
				out * 1.25 + Vector3(-2.4 + k * 0.8, 0, 0),
				0.09,
				0.6,
				tin,
				Vector3(PI * 0.5 - turn, 0, 0)
			)
	part.finish()
	kit.light(Vector3(0, 2.4, 6.0), Color(1.0, 0.6, 0.25), 8.0, 22.0)
