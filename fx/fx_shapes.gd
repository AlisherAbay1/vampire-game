class_name FxShapes
## Сетки предметов, из которых сложены эффекты: перья, лепестки, мыши, сосульки, кости,
## мечи, дуги. Все смотрят вперёд вдоль -Z и единичной длины, каждая строится один раз.

const ARC_STEPS := 24


static func drop(color: Color) -> Mesh:
	return FxMaterials.cached(
		[&"spray", color],
		func() -> Mesh:
			var mesh := SphereMesh.new()
			mesh.radius = 0.07
			mesh.height = 0.34
			mesh.radial_segments = 6
			mesh.rings = 3
			mesh.material = FxMaterials.wet(color)
			return mesh
	)


static func rock(color: Color, size := 0.3) -> Mesh:
	return FxMaterials.cached(
		[&"rock", color, size],
		func() -> Mesh:
			var mesh := SphereMesh.new()
			mesh.radius = size
			mesh.height = size * 1.5
			mesh.radial_segments = 5
			mesh.rings = 2
			mesh.material = FxMaterials.stone(color)
			return mesh
	)


static func shard(color: Color, size := 0.5) -> Mesh:
	return FxMaterials.cached(
		[&"shard", color, size],
		func() -> Mesh:
			var surface := _begin()
			_cone(surface, Vector3.ZERO, Vector3.UP * size * 0.65, size * 0.16, 5)
			_cone(surface, Vector3.ZERO, Vector3.DOWN * size * 0.35, size * 0.16, 5)
			return _finish(surface, FxMaterials.ice(color))
	)


static func icicle(color: Color) -> Mesh:
	return FxMaterials.cached(
		[&"icicle", color],
		func() -> Mesh:
			var surface := _begin()
			_cone(surface, Vector3(0, 0, 0.25), Vector3(0, 0, -0.75), 0.1, 6)
			_cone(surface, Vector3(0, 0, 0.25), Vector3(0, 0, 0.45), 0.1, 6)
			_cone(surface, Vector3(0.05, 0.04, 0.3), Vector3(0.13, 0.07, -0.25), 0.05, 5)
			_cone(surface, Vector3(-0.05, -0.02, 0.32), Vector3(-0.12, -0.06, -0.1), 0.05, 5)
			return _finish(surface, FxMaterials.ice(color))
	)


## Копьё из позвонков с костяным остриём.
static func bone_spear(color: Color) -> Mesh:
	return FxMaterials.cached(
		[&"bone", color],
		func() -> Mesh:
			var surface := _begin()
			_cone(surface, Vector3(0, 0, -0.1), Vector3(0, 0, -0.62), 0.075, 7)
			_cone(surface, Vector3(0, 0, -0.1), Vector3(0, 0, 0.55), 0.06, 7)
			for i in 6:
				var at := Vector3(0, 0, -0.1 + i * 0.09)
				var girth := 1.0 - i * 0.1
				_ball(surface, at, Vector3(0.15, 0.15, 0.05) * girth)
				for fin in 3:
					var out := Vector3.UP.rotated(Vector3.BACK, TAU * fin / 3.0)
					_cone(surface, at, at + (out * 0.15 + Vector3.BACK * 0.07) * girth, 0.03, 4)
			return _finish(surface, FxMaterials.bone(color))
	)


static func feather(color: Color, accent: Color) -> Mesh:
	return FxMaterials.cached(
		[&"feather", color, accent],
		func() -> Mesh:
			var vane := _begin()
			for side: float in [-1.0, 1.0]:
				for i in 9:
					var near := -0.42 + i * 0.09
					var width := 0.115 * sin(clampf((i + 1.0) / 10.0, 0.0, 1.0) * PI * 0.86)
					# Каждая бородка чуть отогнута назад, поэтому край пера зубчатый.
					var tip := Vector3(side * width, 0.02, near + 0.1)
					_triangle(vane, Vector3(0, 0, near), Vector3(0, 0, near + 0.095), tip)
			var mesh := _finish(vane, FxMaterials.sheet(color, 0.35))
			var quill := _begin()
			_cone(quill, Vector3(0, 0, 0.55), Vector3(0, 0, -0.5), 0.014, 4)
			quill.set_material(FxMaterials.glow(accent, 0.8))
			return quill.commit(mesh)
	)


## Лепесток сакуры: изогнутый, с вырезом на краю.
static func petal(color: Color) -> Mesh:
	return FxMaterials.cached(
		[&"petal", color],
		func() -> Mesh:
			var surface := _begin()
			var edge: Array[Vector3] = []
			for i in 13:
				var angle := lerpf(-PI, PI, i / 12.0)
				var notch := 0.07 * exp(-pow((absf(angle)) * 3.0, 2.0))
				var away := 0.34 - notch
				var at := Vector3(sin(angle) * away * 0.85, 0, -cos(angle) * away)
				at.y = absf(at.x) * 0.45
				edge.append(at)
			for i in 12:
				_triangle(surface, Vector3(0, 0, 0.05), edge[i], edge[i + 1])
			return _finish(surface, FxMaterials.sheet(color, 0.3))
	)


## Крыло летучей мыши отдельно от тела, чтобы им можно было махать.
static func bat_wing(color: Color) -> Mesh:
	return FxMaterials.cached(
		[&"wing", color],
		func() -> Mesh:
			var surface := _begin()
			var wrist := Vector3(0.42, 0.1, -0.16)
			var tips: Array[Vector3] = [
				Vector3(1.0, 0.02, 0.02),
				Vector3(0.78, -0.02, 0.32),
				Vector3(0.48, -0.03, 0.42),
				Vector3(0.1, 0, 0.36)
			]
			for i in 3:
				var hollow := (tips[i] + tips[i + 1]) * 0.5 + Vector3(-0.04, 0, -0.1)
				_triangle(surface, wrist, tips[i], hollow)
				_triangle(surface, wrist, hollow, tips[i + 1])
			_triangle(surface, wrist, tips[3], Vector3(0.05, 0, -0.08))
			return _finish(surface, FxMaterials.sheet(color, 0.25))
	)


static func bat_body(color: Color, accent: Color) -> Mesh:
	return FxMaterials.cached(
		[&"bat", color, accent],
		func() -> Mesh:
			var surface := _begin()
			_ball(surface, Vector3(0, 0, 0.08), Vector3(0.2, 0.18, 0.42))
			_ball(surface, Vector3(0, 0.05, -0.2), Vector3(0.2, 0.19, 0.2))
			for side: float in [-1.0, 1.0]:
				var ear := Vector3(0.06 * side, 0.12, -0.18)
				_cone(surface, ear, ear + Vector3(0.05 * side, 0.17, 0.02), 0.045, 4)
			var mesh := _finish(surface, FxMaterials.sheet(color, 0.25))
			var eyes := _begin()
			for side: float in [-1.0, 1.0]:
				_ball(eyes, Vector3(0.055 * side, 0.08, -0.285), Vector3.ONE * 0.05)
			eyes.set_material(FxMaterials.glow(accent, 5.0))
			return eyes.commit(mesh)
	)


## Прямой меч остриём вниз, рукоять наверху. Длина единица.
static func sword(color: Color) -> Mesh:
	return FxMaterials.cached(
		[&"sword", color],
		func() -> Mesh:
			var blade := _begin()
			var half := Vector3(0.05, 0, 0)
			var thick := Vector3(0, 0, 0.016)
			for side: float in [-1.0, 1.0]:
				for face: float in [-1.0, 1.0]:
					var edge := half * side
					var spine := thick * face
					_triangle(
						blade, edge + Vector3.UP * 0.24, spine + Vector3.UP * 0.24, edge * 0.8
					)
					_triangle(blade, spine + Vector3.UP * 0.24, spine, edge * 0.8)
					_triangle(blade, edge * 0.8, spine, Vector3.DOWN * 0.5)
			var steel := FxMaterials.sheet(color.lerp(Color(0.8, 0.82, 0.9), 0.5), 0.35)
			steel.metallic = 0.6
			steel.roughness = 0.2
			var mesh := _finish(blade, steel)
			var hilt := _begin()
			_ball(hilt, Vector3(0, 0.25, 0), Vector3(0.24, 0.035, 0.05))
			_ball(hilt, Vector3(0, 0.36, 0), Vector3(0.036, 0.2, 0.036))
			_ball(hilt, Vector3(0, 0.47, 0), Vector3.ONE * 0.06)
			hilt.set_material(FxMaterials.glow(color, 1.2))
			return hilt.commit(mesh)
	)


## Лопасть вихревого сюрикена: четыре изогнутых лезвия.
static func shuriken() -> Mesh:
	return FxMaterials.cached(
		[&"shuriken"],
		func() -> Mesh:
			var surface := _begin()
			for blade in 4:
				var turn := Basis(Vector3.UP, TAU * blade / 4.0)
				for i in 8:
					var near := _hook(i / 8.0)
					var far := _hook((i + 1) / 8.0)
					surface.set_uv(Vector2(i / 8.0, 0.0))
					_triangle(surface, turn * near[0], turn * near[1], turn * far[1])
					_triangle(surface, turn * near[0], turn * far[1], turn * far[0])
			return surface.commit()
	)


static func _hook(share: float) -> Array[Vector3]:
	var angle := share * 0.75
	var away := lerpf(0.25, 1.0, share)
	var middle := Vector3(sin(angle), 0, -cos(angle)) * away
	var width := 0.2 * (1.0 - share)
	var side := Vector3(cos(angle), 0, sin(angle)) * width
	return [middle - side, middle + side * 0.4]


## Лента по дуге в плоскости XZ. UV.x вдоль дуги, UV.y от внутреннего края к внешнему.
## rise поднимает внешний край: так дуга становится волной.
static func arc(sweep: float, inner: float, rise := 0.0) -> Mesh:
	return FxMaterials.cached(
		[&"arc", snappedf(sweep, 0.01), snappedf(inner, 0.01), snappedf(rise, 0.01)],
		func() -> Mesh:
			var surface := _begin()
			for i in ARC_STEPS:
				for edge: Vector2i in [
					Vector2i(0, 0),
					Vector2i(0, 1),
					Vector2i(1, 1),
					Vector2i(0, 0),
					Vector2i(1, 1),
					Vector2i(1, 0)
				]:
					var share := float(i + edge.x) / ARC_STEPS
					var angle := (share - 0.5) * sweep
					var away := lerpf(inner, 1.0, edge.y)
					surface.set_uv(Vector2(share, edge.y))
					surface.set_normal(Vector3.UP)
					surface.add_vertex(
						Vector3(sin(angle) * away, rise * edge.y, -cos(angle) * away)
					)
			return surface.commit()
	)


## Чаша всплеска: стенка расходится кверху. UV.y растёт к гребню.
static func crown() -> Mesh:
	return FxMaterials.cached(
		[&"crown"],
		func() -> Mesh:
			var mesh := CylinderMesh.new()
			mesh.top_radius = 1.0
			mesh.bottom_radius = 0.62
			mesh.height = 1.0
			mesh.cap_top = false
			mesh.cap_bottom = false
			mesh.radial_segments = 32
			mesh.rings = 3
			var arrays := mesh.surface_get_arrays(0)
			# У цилиндра развёртка идёт сверху вниз и занимает только половину.
			var uv: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
			var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			for i in uv.size():
				uv[i].y = points[i].y + 0.5
			arrays[Mesh.ARRAY_TEX_UV] = uv
			var turned := ArrayMesh.new()
			turned.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
			return turned
	)


static func _begin() -> SurfaceTool:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	return surface


static func _finish(surface: SurfaceTool, material: Material) -> ArrayMesh:
	surface.set_material(material)
	return surface.commit()


static func _triangle(surface: SurfaceTool, a: Vector3, b: Vector3, c: Vector3) -> void:
	surface.set_normal((c - a).cross(b - a).normalized())
	for point: Vector3 in [a, b, c]:
		surface.add_vertex(point)


static func _cone(
	surface: SurfaceTool, from: Vector3, to: Vector3, girth: float, sides: int
) -> void:
	var way := (to - from).normalized()
	var side := way.cross(Vector3.RIGHT if absf(way.y) > 0.9 else Vector3.UP).normalized()
	var up := side.cross(way)
	for i in sides:
		var a := TAU * i / sides
		var b := TAU * (i + 1) / sides
		_triangle(
			surface,
			from + (side * cos(b) + up * sin(b)) * girth,
			from + (side * cos(a) + up * sin(a)) * girth,
			to
		)


static func _ball(surface: SurfaceTool, at: Vector3, extents: Vector3) -> void:
	# Не append_from: он ведёт список индексов и теряет грани, добавленные без него.
	for corner in FxMaterials.pebble().get_faces():
		surface.set_normal((corner / extents).normalized())
		surface.add_vertex(corner * extents + at)
