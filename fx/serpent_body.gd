class_name SerpentBody
extends MeshInstance3D
## Гладкое тело дракона: труба вдоль хребта с гребнем на спине, сетка строится каждый шаг.

const SIDES := 10
## Гребень: каждый второй позвонок выше соседних.
const RIDGE: Array[float] = [1.25, 1.9]

var _shape := ArrayMesh.new()
var _indices: PackedInt32Array = []


func _init() -> void:
	mesh = _shape
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	custom_aabb = AABB(Vector3.ONE * -30.0, Vector3.ONE * 60.0)


## spine: точки хребта от головы, girth: толщина у каждой.
func bend(spine: PackedVector3Array, girth: PackedFloat32Array) -> void:
	var points: PackedVector3Array = []
	var normals: PackedVector3Array = []
	var uvs: PackedVector2Array = []
	for i in spine.size():
		var along := spine[maxi(i - 1, 0)] - spine[mini(i + 1, spine.size() - 1)]
		if along.length_squared() < 0.0001:
			along = Vector3.FORWARD
		var side := along.cross(Vector3.UP)
		side = side.normalized() if side.length_squared() > 0.0001 else Vector3.RIGHT
		var up := side.cross(along).normalized()
		for edge in SIDES + 1:
			var angle := TAU * edge / SIDES
			var out := side * sin(angle) + up * cos(angle)
			var bulge := RIDGE[i % 2] if edge % SIDES == 0 else 1.0
			points.append(spine[i] + out * girth[i] * bulge)
			normals.append(out)
			uvs.append(Vector2(float(i) / spine.size(), float(edge) / SIDES))
	if _indices.is_empty():
		_link(spine.size())
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = points
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_INDEX] = _indices
	_shape.clear_surfaces()
	_shape.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)


func _link(rings: int) -> void:
	var row := SIDES + 1
	for i in rings - 1:
		for edge in SIDES:
			var corner := i * row + edge
			_indices.append_array(
				[corner, corner + row, corner + 1, corner + 1, corner + row, corner + row + 1]
			)
