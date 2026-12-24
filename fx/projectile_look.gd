class_name ProjectileLook
## Внешность снарядов: тело по форме, кольца вокруг крупных сфер и след из частиц.


static func body(projectile: Projectile) -> MeshInstance3D:
	var color := projectile.color
	var size := projectile.size
	var node := MeshInstance3D.new()
	match projectile.shape:
		Projectile.Shape.ORB:
			node.mesh = FxMaterials.ball()
			node.scale = Vector3.ONE * size * 2.0
			node.material_override = FxMaterials.energy(color, 4.0, 1.0)
		Projectile.Shape.BLADE:
			node.mesh = _crescent(size)
			node.rotation.z = randf_range(-0.5, 0.5)
			var edge := FxMaterials.glow(color, 3.0)
			edge.cull_mode = BaseMaterial3D.CULL_DISABLED
			node.material_override = edge
		Projectile.Shape.NEEDLE:
			node.mesh = FxMaterials.spike()
			node.rotation.x = -PI * 0.5
			node.scale = Vector3(size * 0.7, size * 5.0, size * 0.7)
			node.material_override = FxMaterials.glow(color, 3.0)
		Projectile.Shape.BIRD:
			node.mesh = _bird(size)
			node.material_override = FxMaterials.bone(color)
		Projectile.Shape.SKULL:
			node.mesh = _skull(size, color)
		Projectile.Shape.ROCK:
			node.mesh = _rock(size)
			node.material_override = FxMaterials.rock(color)
		Projectile.Shape.COB:
			node.mesh = CornFx.cob_mesh()
			node.scale = Vector3.ONE * size * 4.0
			node.rotation.x = -PI * 0.5
		Projectile.Shape.KERNEL:
			node.mesh = FxMaterials.ball()
			node.scale = Vector3(1.6, 1.3, 2.2) * size
			node.material_override = FxMaterials.glow(color, 0.8)
	return node


## Ширина ленты в размерах снаряда. За кукурузой она тонкая, чтобы были видны сами зёрна.
static func ribbon_share(shape: Projectile.Shape) -> float:
	return 0.15 if shape in [Projectile.Shape.COB, Projectile.Shape.KERNEL] else 0.7


## Вокруг крупной сферы кружатся лезвия второго цвета.
static func orbit(projectile: Projectile) -> Node3D:
	var node := Node3D.new()
	var material := FxMaterials.glow(Color(projectile.accent, 0.8), 3.0)
	var ring := TorusMesh.new()
	ring.inner_radius = projectile.size * 1.35
	ring.outer_radius = projectile.size * 1.5
	for i in 3:
		var arc := MeshInstance3D.new()
		arc.mesh = ring
		arc.scale.y = 0.35
		arc.rotation = Vector3(TAU * i / 3.0, 0.9 * i, 0.6)
		arc.material_override = material
		arc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.add_child(arc)
	var spin := node.create_tween().set_loops()
	spin.tween_property(node, "rotation", Vector3(TAU, TAU * 2.0, 0), 1.1).as_relative()
	return node


static func trail(projectile: Projectile) -> CPUParticles3D:
	var puffs := CPUParticles3D.new()
	var width := minf(projectile.size, 0.6) * 1.6
	puffs.mesh = FxMaterials.puff_mesh(width, Color(projectile.color, 0.7), 2.0)
	puffs.amount = 14
	puffs.lifetime = 0.35
	puffs.gravity = Vector3.UP * 1.5
	puffs.spread = 180.0
	puffs.initial_velocity_max = 0.8
	puffs.scale_amount_curve = FxMaterials.shrink()
	return puffs


static func _rock(size: float) -> SphereMesh:
	var rock := SphereMesh.new()
	rock.radius = size
	rock.height = size * 1.7
	rock.radial_segments = 7
	rock.rings = 4
	return rock


## Плоский полумесяц остриём вперёд.
static func _crescent(size: float) -> ArrayMesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	surface.set_normal(Vector3.UP)
	const STEPS := 16
	for i in STEPS + 1:
		var angle := lerpf(-1.35, 1.35, float(i) / STEPS)
		var outer := Vector3(sin(angle), 0, -cos(angle)) * size
		var thickness := size * 0.38 * cos(angle * 1.16)
		surface.add_vertex(outer)
		surface.add_vertex(outer + Vector3(0, 0, maxf(thickness, 0.0)))
	return surface.commit()


## Глиняная птица: тело и расправленные крылья.
static func _bird(size: float) -> ArrayMesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	_append_ball(surface, size, Vector3.ZERO, Vector3(0.7, 0.6, 1.5))
	_append_ball(surface, size, Vector3(0, 0.25, -0.75), Vector3(0.45, 0.45, 0.55))
	for side: float in [-1.0, 1.0]:
		_append_ball(surface, size, Vector3(0.85 * side, 0.25, 0.1), Vector3(1.5, 0.12, 0.7))
	return surface.commit()


## Череп с глазницами и челюстью.
static func _skull(size: float, color: Color) -> ArrayMesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	_append_ball(surface, size, Vector3(0, 0.2, 0.1), Vector3(1.6, 1.6, 1.8))
	_append_ball(surface, size, Vector3(0, -0.45, -0.35), Vector3(1.0, 0.7, 1.0))
	surface.set_material(FxMaterials.bone(color))
	var mesh := surface.commit()
	var holes := SurfaceTool.new()
	holes.begin(Mesh.PRIMITIVE_TRIANGLES)
	for side: float in [-1.0, 1.0]:
		_append_ball(holes, size, Vector3(0.36 * side, 0.16, -0.62), Vector3(0.5, 0.46, 0.36))
	_append_ball(holes, size, Vector3(0, -0.16, -0.72), Vector3(0.18, 0.26, 0.2))
	for tooth in 4:
		var at := Vector3((tooth - 1.5) * 0.2, -0.5, -0.83)
		_append_ball(holes, size, at, Vector3(0.05, 0.3, 0.1))
	holes.set_material(FxMaterials.dark())
	return holes.commit(mesh)


static func _append_ball(surface: SurfaceTool, size: float, at: Vector3, extents: Vector3) -> void:
	surface.append_from(
		FxMaterials.ball(), 0, Transform3D(Basis.from_scale(extents * size), at * size)
	)
