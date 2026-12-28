class_name ChainLine
extends MultiMeshInstance3D
## Цепь между двумя точками: звенья продеты друг в друга и чуть провисают.

const STEP := 0.17
const MAX_LINKS := 220


## thickness: во сколько раз звенья крупнее обычных.
static func create(parent: Node, color: Color) -> ChainLine:
	var line := ChainLine.new()
	line.multimesh = MultiMesh.new()
	line.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	line.multimesh.mesh = _link(color)
	line.multimesh.instance_count = MAX_LINKS
	line.multimesh.visible_instance_count = 0
	line.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	line.top_level = true
	parent.add_child(line)
	return line


## Натягивает цепь между точками и возвращает, сколько в ней звеньев.
func stretch(from: Vector3, to: Vector3, thickness := 1.0, sag := 0.25) -> int:
	global_position = from
	var way := to - from
	var count := clampi(int(way.length() / (STEP * thickness)), 1, MAX_LINKS)
	var dir := way.normalized() if way.length() > 0.01 else Vector3.FORWARD
	var up := Vector3.RIGHT if absf(dir.y) > 0.95 else Vector3.UP
	var turn := Basis.looking_at(dir, up).scaled(Vector3.ONE * thickness)
	for i in count:
		var place := way * (i + 0.5) / count + Vector3.DOWN * sin(PI * i / count) * sag
		# Каждое следующее звено повёрнуто на четверть.
		multimesh.set_instance_transform(
			i, Transform3D(turn * Basis(Vector3.BACK, i * PI * 0.5), place)
		)
	multimesh.visible_instance_count = count
	return count


static func _link(color: Color) -> Mesh:
	return FxMaterials.cached(
		[&"link", color],
		func() -> Mesh:
			var ring := TorusMesh.new()
			ring.inner_radius = 0.045
			ring.outer_radius = 0.075
			ring.rings = 10
			ring.ring_segments = 5
			var surface := SurfaceTool.new()
			surface.begin(Mesh.PRIMITIVE_TRIANGLES)
			surface.append_from(
				ring, 0, Transform3D(Basis.from_scale(Vector3(0.8, 1, 1.6)), Vector3.ZERO)
			)
			var steel := FxMaterials.sheet(color, 0.35)
			steel.metallic = 0.7
			steel.roughness = 0.3
			surface.set_material(steel)
			return surface.commit()
	)
