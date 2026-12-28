class_name CornFx
## Кукурузные эффекты: початки, зёрна, стебли из земли и попкорн.

const GOLD := Color(1.0, 0.76, 0.12)
const HUSK := Color(0.32, 0.55, 0.12)
const POPPED := Color(1.0, 0.95, 0.78)
const ROWS := 11
const PER_ROW := 9
const STALK_TIME := 0.9

static var _cob: ArrayMesh
static var _popped: ArrayMesh
static var _stalk: ArrayMesh
static var _seed: SphereMesh
static var _fluff: SphereMesh


## Початок остриём вверх, единичной высоты: зёрна рядами и обёртка из листьев.
static func cob_mesh() -> ArrayMesh:
	if _cob == null:
		var grains := SurfaceTool.new()
		grains.begin(Mesh.PRIMITIVE_TRIANGLES)
		for row in ROWS:
			var up := (row + 0.5) / ROWS
			var girth := 0.17 * sqrt(1.0 - pow(up, 3.0))
			for i in PER_ROW:
				var angle := TAU * (i + 0.5 * (row % 2)) / PER_ROW
				var at := Vector3(cos(angle) * girth, up - 0.5, sin(angle) * girth)
				_grain(grains, at, Vector3(0.13, 0.11, 0.13))
		_ball(grains, Vector3.ZERO, Vector3(0.3, 0.95, 0.3))
		grains.set_material(_golden())
		_cob = grains.commit()
		var husk := SurfaceTool.new()
		husk.begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in 5:
			var out := Vector3(cos(TAU * i / 5), 0, sin(TAU * i / 5))
			_leaf(husk, Vector3.DOWN * 0.52, out * 0.32 + Vector3.UP * 0.12, 0.16)
		husk.set_material(_green())
		husk.commit(_cob)
	return _cob


## Раскрывшееся зерно: комок пышных шариков.
static func popcorn_mesh() -> ArrayMesh:
	if _popped == null:
		var puff := SurfaceTool.new()
		puff.begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in 7:
			var out := Vector3(cos(i * 2.4), sin(i * 1.7), sin(i * 2.4)) * 0.3
			_puff(puff, out, Vector3.ONE * (0.55 + 0.1 * (i % 3)))
		var white := FxMaterials.clear_of_eyes(FxMaterials.glow(POPPED, 0.6))
		# Хлопья непрозрачны: сотни прозрачных слоёв друг за другом видеокарта рисует долго.
		white.transparency = BaseMaterial3D.TRANSPARENCY_DISABLED
		puff.set_material(white)
		_popped = puff.commit()
	return _popped


## Стебли с початками вырываются из земли по всему кругу.
static func stalks(parent: Node, pos: Vector3, radius: float) -> void:
	for i in 6:
		var away := sqrt(i / 6.0) * radius * 0.8
		var at := pos + Vector3(cos(i * 2.4), 0, sin(i * 2.4)) * away
		if FxMaterials.blocks_view(parent, at):
			continue
		var stalk := MeshInstance3D.new()
		var size := randf_range(1.0, 1.5)
		stalk.mesh = stalk_mesh()
		parent.add_child(stalk)
		stalk.global_position = at
		stalk.rotation = Vector3(randf_range(-0.2, 0.2), randf() * TAU, randf_range(-0.2, 0.2))
		stalk.scale = Vector3(size, 0.01, size)
		var tween := stalk.create_tween()
		tween.tween_property(stalk, "scale:y", size, 0.14).set_trans(Tween.TRANS_BACK).set_ease(
			Tween.EASE_OUT
		)
		tween.tween_interval(STALK_TIME)
		tween.tween_property(stalk, "scale", Vector3(0.01, 0.01, 0.01), 0.25)
		tween.tween_callback(stalk.queue_free)


## Взрыв попкорна: белые хлопья летят во все стороны.
static func popcorn(parent: Node, pos: Vector3, radius: float) -> void:
	var flakes := CPUParticles3D.new()
	flakes.mesh = popcorn_mesh()
	flakes.amount = int(clampf(radius * 14.0, 16.0, 60.0))
	flakes.lifetime = 1.1
	flakes.one_shot = true
	flakes.explosiveness = 0.95
	flakes.direction = Vector3.UP
	flakes.spread = 75.0
	flakes.initial_velocity_min = radius * 1.6
	flakes.initial_velocity_max = radius * 3.4
	flakes.angular_velocity_min = -400.0
	flakes.angular_velocity_max = 400.0
	flakes.scale_amount_min = 0.2
	flakes.scale_amount_max = 0.5
	flakes.scale_amount_curve = FxMaterials.shrink()
	flakes.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(flakes)
	flakes.global_position = pos + Vector3.UP * 0.4
	flakes.emitting = true
	flakes.finished.connect(flakes.queue_free)


## Стебель с тремя початками, корнем в начале координат.
static func stalk_mesh() -> ArrayMesh:
	if _stalk == null:
		var green := SurfaceTool.new()
		green.begin(Mesh.PRIMITIVE_TRIANGLES)
		var stem := Basis.from_scale(Vector3(0.16, 2.6, 0.16))
		green.append_from(FxMaterials.spike(), 0, Transform3D(stem, Vector3.UP * 1.3))
		for i in 7:
			var out := Vector3(cos(i * 2.4), 0, sin(i * 2.4))
			_leaf(green, Vector3.UP * (0.3 + i * 0.27), out * 0.75 + Vector3.UP * 0.35, 0.14)
		green.set_material(_green())
		_stalk = green.commit()
		var grains := SurfaceTool.new()
		grains.begin(Mesh.PRIMITIVE_TRIANGLES)
		var husks := SurfaceTool.new()
		husks.begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in 3:
			var out := Vector3(cos(i * 2.1), 0, sin(i * 2.1))
			var lean := Basis(Vector3(out.z, 0, -out.x), 0.35) * Basis.from_scale(Vector3.ONE * 0.6)
			var root := out * 0.22 + Vector3.UP * (1.2 + 0.4 * i)
			for part in cob_mesh().get_surface_count():
				var piece := grains if part == 0 else husks
				piece.append_from(cob_mesh(), part, Transform3D(lean, root))
		grains.set_material(_golden())
		grains.commit(_stalk)
		husks.set_material(_green())
		husks.commit(_stalk)
	return _stalk


## Зерно блестит, но не светится: иначе початок сливается в жёлтое пятно.
static func _golden() -> StandardMaterial3D:
	var grain := StandardMaterial3D.new()
	grain.albedo_color = GOLD
	grain.roughness = 0.35
	grain.emission_enabled = true
	grain.emission = GOLD.darkened(0.4)
	grain.emission_energy_multiplier = 0.35
	return grain


static func _green() -> StandardMaterial3D:
	var leaf := StandardMaterial3D.new()
	leaf.albedo_color = HUSK
	leaf.roughness = 0.8
	leaf.cull_mode = BaseMaterial3D.CULL_DISABLED
	return leaf


## Изогнутый лист: поднимается от корня и свисает кончиком.
static func _leaf(surface: SurfaceTool, root: Vector3, reach: Vector3, width: float) -> void:
	var side := reach.cross(Vector3.UP).normalized() * width * 0.5
	var bend := root + reach * 0.6 + Vector3.UP * reach.length() * 0.25
	for corner: Vector3 in [root, bend + side, bend - side, bend + side, root + reach, bend - side]:
		surface.set_normal(Vector3.UP)
		surface.add_vertex(corner)


static func _ball(surface: SurfaceTool, at: Vector3, extents: Vector3) -> void:
	surface.append_from(FxMaterials.ball(), 0, Transform3D(Basis.from_scale(extents), at))


## Зёрен на початке около сотни, поэтому шарик у них грубый.
static func _grain(surface: SurfaceTool, at: Vector3, extents: Vector3) -> void:
	if _seed == null:
		_seed = SphereMesh.new()
		_seed.radial_segments = 6
		_seed.rings = 3
	surface.append_from(_seed, 0, Transform3D(Basis.from_scale(extents), at))


## Хлопьев в залпе десятки, и каждое мельче ладони: граней хватает немногих.
static func _puff(surface: SurfaceTool, at: Vector3, extents: Vector3) -> void:
	if _fluff == null:
		_fluff = SphereMesh.new()
		_fluff.radial_segments = 9
		_fluff.rings = 4
	surface.append_from(_fluff, 0, Transform3D(Basis.from_scale(extents), at))
