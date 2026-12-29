class_name Lightning
## Разряды: ломаная жила с заревом и ответвлениями. Нитей заготовлено по нескольку на каждую
## длину: молнии бьют десятками в секунду, и гнуть каждую заново слишком долго.

const SHADER := preload("res://fx/shaders/bolt.gdshader")
## Зарево шире самой жилы во столько раз.
const HALO := 5.0
const STEP := 0.7
## Длины заготовок, метров. Нить растягивается до нужной длины от ближайшей.
const LENGTHS: Array[float] = [1.5, 3.0, 6.0, 12.0, 24.0, 70.0]
const VARIANTS := 5


static func strike(
	parent: Node, from: Vector3, to: Vector3, color: Color, width := 0.07, time := 0.22
) -> void:
	var length := from.distance_to(to)
	if length < 0.05 or FxBudget.share(parent, (from + to) * 0.5) <= 0.0:
		return
	var mat := FxMaterials.two_color(SHADER, color, color, 2.6)
	mat.set_shader_parameter(&"width", width * HALO)
	var node := Fx.prop(parent, _thread(length), mat, from)
	var way := (to - from) / length
	var up := Vector3.RIGHT if absf(way.y) > 0.95 else Vector3.UP
	node.basis = Basis.looking_at(way, up) * Basis.from_scale(Vector3(1, 1, length))
	node.extra_cull_margin = 1.0
	var tween := node.create_tween()
	tween.tween_method(Fx.fader(mat), 1.0, 0.55, time * 0.3)
	tween.tween_method(Fx.fader(mat), 1.0, 0.0, time * 0.7)
	tween.tween_callback(node.queue_free)


## Короткие разряды во все стороны от точки.
static func crackle(parent: Node, at: Vector3, color: Color, radius: float, amount := 5) -> void:
	for i in FxBudget.some(parent, at, amount):
		var dir := Vector3(randf_range(-1, 1), randf_range(-0.4, 1), randf_range(-1, 1))
		var tip := at + dir.normalized() * radius * randf_range(0.6, 1.1)
		strike(parent, at, tip, color, 0.045, randf_range(0.15, 0.35))


## Нить единичной длины вдоль -Z с изломами в метрах.
static func _thread(length: float) -> Mesh:
	var nominal := LENGTHS[-1]
	for candidate in LENGTHS:
		if length <= candidate * 1.4:
			nominal = candidate
			break
	return FxMaterials.cached([&"bolt", nominal, randi() % VARIANTS], _spin.bind(nominal))


static func _spin(length: float) -> Mesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var tip := Vector3.FORWARD * length
	var line := _path(Vector3.ZERO, tip)
	_lay(surface, line, 1.0, length)
	for i in clampi(line.size() / 5, 1, 4):
		var root := line[randi_range(1, line.size() - 2)]
		var away := length * randf_range(0.12, 0.3)
		var turn := Vector3(randf_range(-1, 1), randf_range(-1, 0.6), randf_range(-1, 1))
		var end := root + (Vector3.FORWARD * 0.6 + turn).normalized() * minf(away, 4.0)
		_lay(surface, _path(root, end), 0.5, length)
	return surface.commit()


static func _path(from: Vector3, to: Vector3) -> PackedVector3Array:
	var steps := clampi(int(from.distance_to(to) / STEP), 4, 40)
	var forward := (to - from).normalized()
	var side := forward.cross(Vector3.UP)
	side = Vector3.RIGHT if side.length() < 0.1 else side.normalized()
	var up := side.cross(forward)
	var points: PackedVector3Array = [from]
	var drift := Vector2.ZERO
	for i in range(1, steps):
		var share := float(i) / steps
		drift = drift * 0.6 + Vector2(randf_range(-1, 1), randf_range(-1, 1)) * 0.34
		var hold := minf(minf(share, 1.0 - share) * 6.0, 1.0)
		points.append(from.lerp(to, share) + (side * drift.x + up * drift.y) * hold)
	points.append(to)
	return points


## Лента без ширины: оба края лежат на нити, разводит их шейдер. К концу сужается.
static func _lay(
	surface: SurfaceTool, points: PackedVector3Array, girth: float, length: float
) -> void:
	var last := points.size() - 1
	for i in last:
		for corner: Vector2i in [
			Vector2i(0, 0),
			Vector2i(0, 1),
			Vector2i(1, 1),
			Vector2i(0, 0),
			Vector2i(1, 1),
			Vector2i(1, 0)
		]:
			var at := i + corner.x
			var along := points[mini(at + 1, last)] - points[maxi(at - 1, 0)]
			var share := float(at) / last
			surface.set_normal(along.normalized())
			surface.set_uv(Vector2(share, corner.y))
			surface.set_uv2(Vector2(girth * lerpf(1.0, 0.45, share), 0))
			surface.add_vertex(points[at] * Vector3(1, 1, 1.0 / length))
