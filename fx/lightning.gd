class_name Lightning
## Разряды: ломаная жила с заревом и ответвлениями.

const SHADER := preload("res://fx/shaders/bolt.gdshader")
## Зарево шире самой жилы во столько раз.
const HALO := 5.0
const STEP := 0.7


static func strike(
	parent: Node, from: Vector3, to: Vector3, color: Color, width := 0.07, time := 0.22
) -> void:
	var mat := FxMaterials.two_color(SHADER, color, color, 2.6)
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var camera := parent.get_viewport().get_camera_3d()
	var eye := camera.global_position if camera else from + Vector3.UP
	var line := _path(from, to)
	_ribbon(surface, line, width * HALO, eye)
	for i in clampi(line.size() / 5, 1, 4):
		var root := line[randi_range(1, line.size() - 2)]
		var away := (to - from).length() * randf_range(0.12, 0.3)
		var turn := Vector3(randf_range(-1, 1), randf_range(-1, 0.6), randf_range(-1, 1))
		var tip := root + ((to - from).normalized() * 0.6 + turn).normalized() * minf(away, 4.0)
		_ribbon(surface, _path(root, tip), width * HALO * 0.5, eye)
	var node := Fx.prop(parent, surface.commit(), mat, Vector3.ZERO)
	var tween := node.create_tween()
	tween.tween_method(Fx.fader(mat), 1.0, 0.55, time * 0.3)
	tween.tween_method(Fx.fader(mat), 1.0, 0.0, time * 0.7)
	tween.tween_callback(node.queue_free)


## Короткие разряды во все стороны от точки.
static func crackle(parent: Node, at: Vector3, color: Color, radius: float, amount := 5) -> void:
	for i in amount:
		var dir := Vector3(randf_range(-1, 1), randf_range(-0.4, 1), randf_range(-1, 1))
		var tip := at + dir.normalized() * radius * randf_range(0.6, 1.1)
		strike(parent, at, tip, color, 0.045, randf_range(0.15, 0.35))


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


## Лента лицом к камере. К концу сужается.
static func _ribbon(
	surface: SurfaceTool, points: PackedVector3Array, width: float, eye: Vector3
) -> void:
	var edges: Array[Vector3] = []
	var last := points.size() - 1
	for i in points.size():
		var along := points[mini(i + 1, last)] - points[maxi(i - 1, 0)]
		var side := along.cross(points[i] - eye).normalized()
		edges.append(side * width * lerpf(1.0, 0.45, float(i) / last))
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
			surface.set_uv(Vector2(float(at) / last, corner.y))
			surface.add_vertex(points[at] + edges[at] * (corner.y * 2.0 - 1.0))
