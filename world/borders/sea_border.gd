class_name SeaBorder
extends MapBorder
## Волнорез, за которым открытое море и чёрные силуэты кораблей.

const SEA := 170.0


func build(kit: CityKit, edge: float) -> void:
	super(kit, edge)
	var water := kit.ground("harbor", CityKit.Ground.WATER, PortProps.WATER)
	for side: float in [-1.0, 1.0]:
		var away := (edge + SEA * 0.5 + 5.0) * side
		kit.box(Vector3(away, -0.9, 0), Vector3(SEA, 0.1, edge * 2 + SEA * 2), water, false)
		kit.box(Vector3(0, -0.9, away), Vector3(edge * 2 + 10.0, 0.1, SEA), water, false)


func _segment(kit: CityKit, at: Vector3, out: Vector3) -> void:
	var rng := kit.rng
	var wall := PortProps.concrete(kit)
	var along := out.cross(Vector3.UP).abs()
	kit.box(
		at + out * 2.0 + Vector3.UP * 0.9, along * 12.0 + out.abs() * 3.0 + Vector3.UP * 1.8, wall
	)
	for i in 4:
		var block := at + out * rng.randf_range(4.5, 8.0) + along * (i * 3.0 - 4.5)
		var size := Vector3.ONE * rng.randf_range(1.8, 3.0)
		var tilt := Vector3(rng.randf(), rng.randf(), rng.randf())
		kit.box(block + Vector3.DOWN * 0.4, size, wall, false, tilt)
	if rng.randf() < 0.14:
		_ship(kit, at + out * rng.randf_range(45.0, 100.0), out)


func _ship(kit: CityKit, at: Vector3, out: Vector3) -> void:
	var black := kit.flat("far_ship", Color(0.02, 0.035, 0.04), 1.0)
	var glow := kit.glow("port_lamp", PortProps.LAMP)
	var turn := Vector3(0, atan2(out.x, out.z), 0)
	var spin := Basis.from_euler(turn)
	kit.box(at + Vector3.UP * 3.0, Vector3(46.0, 8.0, 9.0), black, false, turn)
	kit.box(at + spin * Vector3(-15, 12, 0), Vector3(9.0, 12.0, 8.0), black, false, turn)
	kit.cylinder(at + spin * Vector3(-15, 20, 0), 1.6, 7.0, black, false)
	for i in 5:
		kit.box(at + spin * Vector3(-18 + i * 1.6, 15, -4.1), Vector3.ONE, glow, false, turn)
