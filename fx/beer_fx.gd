class_name BeerFx
## Пиво: кружка, бочка, брызги и пена.

const AMBER := Color(1.0, 0.6, 0.08)
const FOAM := Color(1.0, 0.95, 0.82)
const WOOD := Color(0.36, 0.2, 0.09)
const IRON := Color(0.3, 0.3, 0.34)
const BUBBLES := 9


## Кружка единичной высоты, ручкой вправо, с шапкой пены.
static func mug() -> Node3D:
	var holder := Node3D.new()
	var beer := _solid(AMBER, 0.12, 0.55)
	_part(holder, _barrel(0.34, 0.34, 0.8), beer, Vector3.UP * 0.45)
	var iron := _metal(IRON.lightened(0.25))
	for height: float in [0.06, 0.74]:
		_part(holder, _hoop(0.31, 0.39), iron, Vector3.UP * height)
	for i in 8:
		var out := Vector3(cos(TAU * i / 8), 0, sin(TAU * i / 8)) * 0.345
		var rib := _part(holder, FxMaterials.box(), iron, out + Vector3.UP * 0.4)
		rib.scale = Vector3(0.05, 0.68, 0.05)
		rib.rotation.y = -TAU * i / 8
	var handle := _part(holder, _hoop(0.17, 0.26), iron, Vector3(0.5, 0.42, 0))
	handle.rotation.x = PI * 0.5
	handle.scale = Vector3(1.0, 1.0, 1.25)
	var froth := _solid(FOAM, 0.9, 0.3)
	for i in BUBBLES:
		var away := 0.0 if i == 0 else 0.24
		var at := Vector3(cos(i * 0.785) * away, 0.86 + 0.05 * (i % 3), sin(i * 0.785) * away)
		var bubble := _part(holder, FxMaterials.ball(), froth, at)
		bubble.scale = Vector3.ONE * (0.42 if i == 0 else 0.27)
	return holder


## Дубовая бочка с обручами, единичной высоты.
static func keg() -> Node3D:
	var holder := Node3D.new()
	var wood := _solid(WOOD, 0.75, 0.25)
	_part(holder, _barrel(0.32, 0.42, 0.5), wood, Vector3.UP * 0.25)
	_part(holder, _barrel(0.42, 0.32, 0.5), wood, Vector3.DOWN * 0.25)
	var iron := _metal(IRON)
	for height: float in [-0.42, -0.16, 0.16, 0.42]:
		var girth := 0.44 - absf(height) * 0.2
		_part(holder, _barrel(girth, girth, 0.07), iron, Vector3.UP * height)
	_part(holder, _barrel(0.06, 0.06, 0.12), iron, Vector3(0, 0, -0.42)).rotation.x = PI * 0.5
	return holder


## Бочка или кружка разлетелась: янтарные брызги и хлопья пены.
static func splash(parent: Node, pos: Vector3, radius: float) -> void:
	Puffs.spray(parent, pos, AMBER, radius * 16.0, 3.0 + radius * 2.0)
	Puffs.cloud(parent, pos, FOAM, radius * 0.6, 0.7, -1.0, 0.7)
	Sound.play(&"splash", pos)


## Волна пены по земле.
static func foam(parent: Node, pos: Vector3, radius: float) -> void:
	Fx.shockwave(parent, pos, AMBER, radius, FOAM)
	for i in 10:
		var out := Vector3(cos(TAU * i / 10), 0, sin(TAU * i / 10)) * radius * 0.6
		Puffs.cloud(parent, pos + out + Vector3.UP * 0.4, FOAM, 1.1, 0.9, 0.2, 0.7)
	Puffs.spray(parent, pos + Vector3.UP, AMBER, 60, 9.0)


static func _solid(color: Color, roughness: float, energy: float) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = roughness
	mat.emission_enabled = true
	mat.emission = color
	mat.emission_energy_multiplier = energy
	return FxMaterials.clear_of_eyes(mat)


static func _metal(color: Color) -> StandardMaterial3D:
	var iron := _solid(color, 0.4, 0.05)
	iron.metallic = 0.7
	return iron


static func _barrel(top: float, bottom: float, height: float) -> Mesh:
	return FxMaterials.cached(
		[&"barrel", top, bottom, height],
		func() -> Mesh:
			var mesh := CylinderMesh.new()
			mesh.top_radius = top
			mesh.bottom_radius = bottom
			mesh.height = height
			mesh.radial_segments = 16
			mesh.rings = 1
			return mesh
	)


static func _hoop(inner: float, outer: float) -> Mesh:
	return FxMaterials.cached(
		[&"hoop", inner, outer],
		func() -> Mesh:
			var hoop := TorusMesh.new()
			hoop.inner_radius = inner
			hoop.outer_radius = outer
			hoop.rings = 32
			hoop.ring_segments = 10
			return hoop
	)


static func _part(parent: Node3D, mesh: Mesh, material: Material, at: Vector3) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.material_override = material
	node.position = at
	parent.add_child(node)
	return node
