class_name PondBlock
extends SnowBlock
## Замёрзший пруд с изогнутым мостом и кровавой полыньёй. Здесь начинается игра.


func build(kit: CityKit, center: Vector3) -> void:
	var ice := kit.ground("pond_ice", CityKit.Ground.ICE, Color(0.2, 0.42, 0.58))
	kit.cylinder(center + Vector3.UP * 0.05, 9.0, 0.06, ice, false)
	var red := kit.flat("lacquer", Color(0.55, 0.06, 0.05), 0.45)
	var middle := center + Vector3(0, 0, -5.0)
	for i in 11:
		var share := i / 10.0 - 0.5
		var lift := 1.7 * (1.0 - 4.0 * share * share)
		var at := middle + Vector3(share * 15.0, 0.12 + lift, 0)
		kit.box(at, Vector3(1.6, 0.22, 3.2), red, true, Vector3(0, 0, -share * 0.85))
		for side: float in [-1.45, 1.45]:
			kit.box(at + Vector3(0, 0.6, side), Vector3(0.12, 1.1, 0.12), red, false)
	for side: float in [-1.0, 1.0]:
		SnowProps.stone_lantern(kit, center + Vector3(9.8 * side, 0, 3.0))
		SnowProps.pine(kit, center + Vector3(10.0 * side, 0, -10.0), 9.0)
		SnowProps.pine(kit, center + Vector3(10.2 * side, 0, 9.5), 7.0)
	# Кровь протопила во льду полынью.
	kit.cylinder(center + Vector3(0, 0.07, 1.2), 2.4, 0.08, SnowProps.snow(kit), false)
	kit.attach(BloodSpring.create(center + Vector3(0, 0.16, 1.2), 2.1))
	SnowProps.torii(kit, center + Vector3(0, 0, -10.6), 1.2)
	kit.light(center + Vector3.UP * 4.0, Color(0.5, 0.75, 1.0), 2.0, 18.0)
