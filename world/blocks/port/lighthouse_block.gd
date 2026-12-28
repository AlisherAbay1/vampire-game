class_name LighthouseBlock
extends PortBlock
## Маяк: по спирали можно подняться к лампе, а её луч обходит весь порт.

const HALF := 3.6
const HEIGHT := 26.0


func build(kit: CityKit, center: Vector3) -> void:
	var white := kit.masonry("lighthouse", Color(0.5, 0.52, 0.52))
	var red := kit.flat("light_red", Color(0.45, 0.05, 0.05), 0.6)
	var rock := kit.flat("sea_rock", Color(0.13, 0.15, 0.17), 0.7)
	for i in 14:
		var turn := TAU * i / 14.0
		var size := kit.rng.randf_range(2.0, 3.6)
		var at := center + Vector3(cos(turn), 0, sin(turn)) * kit.rng.randf_range(8.4, 9.6)
		kit.sphere(at, Vector3(size, size * 0.8, size), rock)
	kit.box(center + Vector3.UP * HEIGHT * 0.5, Vector3(HALF * 2, HEIGHT, HALF * 2), white)
	for level: float in [7.0, 15.0, 23.0]:
		kit.box(
			center + Vector3.UP * level, Vector3(HALF * 2 + 0.1, 3.0, HALF * 2 + 0.1), red, false
		)
	CityProps.spiral(kit, center, HALF, HEIGHT, 7, 2.2, PortProps.concrete(kit))
	var deck := center + Vector3.UP * HEIGHT
	kit.box(deck, Vector3(HALF * 2 + 4.0, 0.5, HALF * 2 + 4.0), PortProps.concrete(kit))
	kit.cylinder(
		deck + Vector3.UP * 2.0, 1.5, 3.4, kit.glow("lighthouse_lamp", Color(1.0, 0.92, 0.65), 3.5)
	)
	for i in 8:
		var turn := TAU * i / 8.0
		var post := deck + Vector3(cos(turn), 0, sin(turn)) * 2.3
		kit.box(post + Vector3.UP * 2.0, Vector3(0.16, 3.6, 0.16), red, false)
	kit.cone(deck + Vector3.UP * 5.2, 3.2, 3.0, red)
	kit.cylinder(deck + Vector3(3.6, 0.4, 3.6), 1.3, 0.3, PortProps.concrete(kit), false)
	kit.attach(BloodSpring.create(deck + Vector3(3.6, 0.58, 3.6), 1.2))
	kit.attach(_beam(deck + Vector3.UP * 2.4))


func _beam(at: Vector3) -> Spinner:
	var beam := Spinner.create(at, Vector3(0, 0.45, 0))
	for side: float in [0.0, PI]:
		var lamp := SpotLight3D.new()
		lamp.rotation.y = side
		lamp.light_color = Color(1.0, 0.94, 0.75)
		lamp.light_energy = 14.0
		lamp.spot_range = 120.0
		lamp.spot_angle = 9.0
		lamp.rotation.x = -0.2
		beam.add_child(lamp)
		var ray := Fx.part(beam, _cone(), FxMaterials.glow(Color(1.0, 0.94, 0.75, 0.07), 0.8))
		ray.position = Basis.from_euler(Vector3(-0.1, side, 0)) * Vector3(0, 0, -32.0)
		ray.rotation = Vector3(-0.1 + PI * 0.5, side, 0)
	return beam


static func _cone() -> Mesh:
	var cone := CylinderMesh.new()
	cone.top_radius = 0.4
	cone.bottom_radius = 5.0
	cone.height = 60.0
	cone.radial_segments = 16
	cone.rings = 1
	cone.cap_top = false
	cone.cap_bottom = false
	return cone
