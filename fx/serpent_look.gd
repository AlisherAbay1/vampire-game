class_name SerpentLook
## Из чего сделан дракон: шкура, морда и то, что с него сыплется.


static func skin(serpent: Serpent) -> ShaderMaterial:
	var color := serpent.color
	var accent := serpent.accent
	match serpent.matter:
		Matter.Kind.WATER, Matter.Kind.BLOOD:
			var clear := 1.0 if serpent.matter == Matter.Kind.WATER else 0.0
			var water := FxMaterials.water(color, accent, clear, 0.0)
			water.set_shader_parameter(&"grain", Vector2(26.0, 4.0))
			return water
		Matter.Kind.FIRE, Matter.Kind.BLACK_FIRE:
			return FxMaterials.two_color(FxMaterials.FIREBALL, color, accent, 1.4)
	return FxMaterials.energy(color, 1.4, 0.45)


## Брызги, пламя или искры вдоль пути.
static func trail(serpent: Serpent) -> CPUParticles3D:
	var size := serpent.size
	match serpent.matter:
		Matter.Kind.FIRE, Matter.Kind.BLACK_FIRE:
			return Puffs.trail(Puffs.flame_mesh(size, serpent.color, serpent.accent), 40, 0.8, size)
		Matter.Kind.LIGHTNING:
			return Puffs.trail(FxMaterials.spark_mesh(serpent.color), 40, 0.6, size * 1.2)
	var drops := Puffs.trail(FxShapes.drop(serpent.color.lightened(0.4)), 48, 0.9, size * 0.6)
	drops.gravity = Vector3.DOWN * 12.0
	drops.initial_velocity_max = 3.0
	return drops


## Пасть, рога, усы и горящие глаза. Морда смотрит вдоль -Z.
static func head(accent: Color, skin: Material) -> Node3D:
	var node := Node3D.new()
	var bright := FxMaterials.glow(accent, 3.0)
	_blob(node, Vector3.ZERO, Vector3(1.0, 0.9, 1.3), skin)
	_blob(node, Vector3(0, 0.12, -0.85), Vector3(0.62, 0.36, 1.1), skin)
	_blob(node, Vector3(0, -0.32, -0.7), Vector3(0.5, 0.2, 0.95), skin)
	for side: float in [-1.0, 1.0]:
		_blob(node, Vector3(0.33 * side, 0.3, -0.42), Vector3.ONE * 0.2, bright)
		_spike(node, Vector3(0.3 * side, 0.5, 0.45), Vector3(0.9, 0, -0.25 * side), 1.3, bright)
		_spike(node, Vector3(0.6 * side, 0.05, 0.5), Vector3(1.2, 0, -0.9 * side), 0.8, skin)
		for tooth in 3:
			var at := Vector3(0.2 * side, -0.1, -0.7 - tooth * 0.22)
			_spike(node, at, Vector3(PI, 0, 0), 0.24, bright)
	return node


static func _blob(parent: Node3D, at: Vector3, extents: Vector3, material: Material) -> void:
	_part(parent, FxMaterials.ball(), at, material).scale = extents


static func _spike(
	parent: Node3D, at: Vector3, angles: Vector3, length: float, material: Material
) -> void:
	var cone := CylinderMesh.new()
	cone.top_radius = 0.0
	cone.bottom_radius = length * 0.13
	cone.height = length
	cone.radial_segments = 6
	cone.rings = 1
	_part(parent, cone, at, material).rotation = angles


static func _part(parent: Node3D, mesh: Mesh, at: Vector3, material: Material) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.position = at
	part.material_override = material
	part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(part)
	return part
